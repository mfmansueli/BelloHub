//
//  ConsentCopyViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The signed copy of one consent by link (D188 12.4): read from the vault, made into a PDF on the iPhone, shown, and
/// shared only when she asks (a protected file, removed when the screen goes). Opening it is looking at it (D231): a
/// consent signed by link leaves "To review" once its copy is shown.
@MainActor
@Observable
final class ConsentCopyViewModel {
    enum Phase: Equatable {
        case loading
        case ready
        /// The consent is not here any more (deleted, or the client was).
        case missing
        case failed
    }

    private(set) var phase = Phase.loading
    private(set) var copy: ConsentCopy?
    private(set) var pdf: Data?
    /// The PDF as a file for the share sheet, written once she opens the screen.
    private(set) var shareFile: ProtectedTemporaryFile?

    let clientID: UUID
    let consentID: UUID
    private let vault: VaultService
    private let forms: (any FormVersionProviding)?
    /// Where the seen mark is written and the lists that wait for her learn it; nil in previews.
    private let responses: FormResponseService?
    private let professionalName: String
    private let locale: Locale
    private let timeZone: TimeZone
    /// The system print sheet (Managers/Print, F17); a fake in tests.
    private let printer: any DocumentPrinting

    init(
        clientID: UUID, consentID: UUID, vault: VaultService, forms: (any FormVersionProviding)?,
        responses: FormResponseService? = nil, professionalName: String, locale: Locale, timeZone: TimeZone,
        printer: any DocumentPrinting = SystemDocumentPrinter()
    ) {
        self.printer = printer
        self.clientID = clientID
        self.consentID = consentID
        self.vault = vault
        self.forms = forms
        self.responses = responses
        self.professionalName = professionalName
        self.locale = locale
        self.timeZone = timeZone
    }

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard let repository = vault.repository else {
            phase = .failed
            return
        }
        do {
            guard let record = try await repository.consents(for: clientID).first(where: { $0.id == consentID }) else {
                phase = .missing
                return
            }
            let form = await version(of: record)
            guard let made = ConsentCopyRules.copy(
                of: record, form: form, professionalName: professionalName, locale: locale, timeZone: timeZone
            ) else {
                phase = .missing
                return
            }
            copy = made
            let data = ConsentCopyPDFRenderer().render(made)
            pdf = data
            shareFile?.remove()
            shareFile = try? ProtectedTemporaryFile.write(data, named: Self.fileName(made))
            phase = .ready
            // A failed write changes nothing on this screen: it stays to review, and the next opening tries again.
            try? await responses?.markSeen(record)
        } catch {
            phase = .failed
        }
    }

    /// "Print" (F17): the PDF as it is shown, through the system print sheet; nothing is kept.
    func printCopy() {
        guard let pdf, let copy else { return }
        printer.printPDF(pdf, jobName: copy.title)
    }

    /// The screen went: the shared file goes too.
    func close() {
        shareFile?.remove()
        shareFile = nil
    }

    /// The version she has of the consent signed (her other iPhone may have made it: the forms are read again once).
    private func version(of record: ConsentRecord) async -> CustomForm? {
        guard let formID = record.consentFormID, let version = record.textVersion else { return nil }
        if let found = forms?.version(version, of: formID) { return found }
        try? await forms?.load()
        return forms?.version(version, of: formID)
    }

    /// The consent's own title as the file name, without characters a file name cannot hold.
    static func fileName(_ copy: ConsentCopy) -> String {
        let allowed = copy.title.unicodeScalars.filter { !CharacterSet(charactersIn: "/\\:?%*|\"<>").contains($0) }
        let name = String(String.UnicodeScalarView(allowed)).trimmingCharacters(in: .whitespacesAndNewlines)
        return (name.isEmpty ? "Consent" : String(name.prefix(80))) + ".pdf"
    }
}
