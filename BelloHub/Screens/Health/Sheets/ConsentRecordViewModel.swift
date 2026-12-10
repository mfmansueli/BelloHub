//
//  ConsentRecordViewModel.swift
//  BelloHub
//

import Foundation
import Observation
import UniformTypeIdentifiers

/// The consent sheet (D55): a new record, or an existing one being edited. The kind, a label in her words, signed or
/// not, the date, a note and an optional photo or file of the real signed paper. A photo goes through the photo
/// pipeline (resized, no metadata); a file is read once and kept as bytes. Everything is sealed in the vault when she
/// saves; nothing reaches a log, the network or the photo library.
@MainActor
@Observable
final class ConsentRecordViewModel: Identifiable {
    let id = UUID()
    var draft: ConsentRecordDraft
    private(set) var isSaving = false
    private(set) var isPreparingDocument = false
    private(set) var errorMessage: String?
    private(set) var didSave = false
    /// She asked to delete: the sheet shows the confirmation.
    var isConfirmingDelete = false

    /// The record being edited, nil for a new one.
    let existing: ConsentRecord?
    /// The client's visits, newest first, offered as the visit this document belongs to. Linking is optional: a
    /// document can stand on its own, and a visit's record never depends on a document.
    let visits: [TreatmentRecord]
    /// Her consents (current versions), offered as "Which consent" this paper is (A21b).
    let consents: [CustomForm]
    let clientID: UUID
    private let repository: any HealthRepository
    private let preparer: PaperDocumentPreparer
    private let titleReader: any PaperTitleReading
    /// The name read from the scanned sheet, while it is still the label.
    private var readTitle: String?
    private let toasts: ToastService?
    /// The draft as the sheet opened, so Close can ask before throwing her changes away (CLI-15).
    private let initialDraft: ConsentRecordDraft
    private let now: @Sendable () -> Date
    /// Made once, so saving again after a failure updates the same record instead of adding a second one.
    private let recordID: UUID

    init(
        clientID: UUID,
        existing: ConsentRecord? = nil,
        kind: ConsentKind = .treatment,
        repository: any HealthRepository,
        visits: [TreatmentRecord] = [],
        consents: [CustomForm] = [],
        photos: any PhotoProcessing = ImageIOPhotoProcessing(),
        files: any ConsentDocumentReading = SystemConsentDocumentReader(),
        combiner: any ScannedPagesCombining = PDFScannedPagesCombiner(),
        titleReader: any PaperTitleReading = VisionPaperTitleReader.make(),
        toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() },
        makeID: @Sendable () -> UUID = { UUID() }
    ) {
        self.clientID = clientID
        self.existing = existing
        self.repository = repository
        self.visits = visits
        self.consents = consents
        self.preparer = PaperDocumentPreparer(photos: photos, files: files, combiner: combiner)
        self.titleReader = titleReader
        self.toasts = toasts
        self.now = now
        self.recordID = existing?.id ?? makeID()
        let draft = existing.map { ConsentRecordRules.draft(from: $0, now: now()) }
            ?? ConsentRecordDraft(kind: kind, signedAt: now())
        self.draft = draft
        self.initialDraft = draft
    }

    // MARK: - What the sheet shows

    var isEditing: Bool { existing != nil }

    var allowedFileTypes: [UTType] { preparer.allowedFileTypes }

    var canSave: Bool { !isSaving && !isPreparingDocument && ConsentRecordRules.canSave(draft) }

    /// Something changed since the sheet opened: Close asks first, and a swipe down does not close it.
    var hasChanges: Bool { !didSave && draft != initialDraft }

    // MARK: - Document

    /// A picture she took or picked: prepared like a treatment photo (never more than 2048 px, no metadata).
    func attachPhoto(_ source: Data) async {
        await attach { try await preparer.photo(source) }
    }

    /// The file importer's result. A picture chosen as a file is prepared as a photo; a PDF is kept as it is.
    func attachFile(_ outcome: Result<URL, any Error>) async {
        guard case .success(let url) = outcome else { return documentUnavailable() }
        await attach { try await preparer.file(at: url) }
    }

    /// A scan of the paper (CLI-15): one page is kept as a photo, several as one PDF. The name is read from the top of
    /// the first page when she has not written one (D188 H2.4, on the iPhone, no AI); she only checks it.
    func attachScan(_ pages: [Data]) async {
        guard let first = pages.first else { return }
        await attach { try await preparer.scan(pages) }
        guard draft.document != nil, draft.label.trimmingCharacters(in: .whitespaces).isEmpty,
              let title = await titleReader.title(ofPage: first) else { return }
        draft.label = title
        readTitle = title
    }

    /// The name came from the paper and she has not changed it: the field says so.
    var showsReadTitle: Bool { readTitle != nil && readTitle == draft.label }

    // MARK: - Which consent

    /// The consent this paper is, nil when it is none of hers. A health form is never tied (`ConsentRecordRules.record`),
    /// so with that kind the Signed switch comes back.
    var chosenConsentID: UUID? {
        get { draft.kind == .healthForm ? nil : draft.consentFormID }
        set { ConsentRecordRules.choose(consents.first { $0.formID == newValue }, in: &draft, consents: consents) }
    }

    /// A health form is not one of her consents; with none in her library there is nothing to choose.
    var offersConsents: Bool { !consents.isEmpty && draft.kind != .healthForm }

    private func attach(_ prepare: () async throws -> ConsentDocument) async {
        guard !isPreparingDocument else { return }
        isPreparingDocument = true
        errorMessage = nil
        defer { isPreparingDocument = false }
        do {
            draft.document = try await prepare()
        } catch {
            errorMessage = String(interface: PaperDocumentWording.error(error))
        }
    }

    func removeDocument() {
        draft.document = nil
    }

    /// The picker or the file importer gave nothing to read: nothing changed in the sheet, so the toast says it (C37).
    func documentUnavailable() {
        toasts?.show(HealthToast.fileFailed.text, kind: HealthToast.fileFailed.kind)
    }

    // MARK: - Saving

    /// Fire-and-forget entry point for the button; `saveAsync()` is what tests await.
    func save() {
        Task { await saveAsync() }
    }

    func saveAsync() async {
        guard canSave else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        let record = ConsentRecordRules.record(
            from: draft, clientID: clientID, id: recordID, createdAt: existing?.createdAt ?? now(), now: now()
        )
        do {
            try await repository.save(record)
            toasts?.showOnReturn(HealthToast.saved.text)
            didSave = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("health.error.save"))
        }
    }

    // MARK: - Deleting

    func delete() {
        Task { await deleteAsync() }
    }

    /// Removes the record being edited. A new record has nothing to delete.
    func deleteAsync() async {
        guard let existing, !isSaving else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            try await repository.deleteConsent(id: existing.id)
            toasts?.showOnReturn(HealthToast.deleted.text)
            didSave = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("health.error.save"))
        }
    }
}
