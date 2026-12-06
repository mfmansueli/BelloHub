//
//  ClientFileViewModel.swift
//  BelloHub
//

import Foundation
import Observation
import UniformTypeIdentifiers

/// The File sheet (D188 H2.5): an exam, a report or a prescription the client brought or sent on WhatsApp. The paper
/// or file first, then what it is (chips that change with her profession), its name and its day. It goes to Documents
/// → Kept → Files, sealed in the vault. A file the client sent through a link opens here too, to be named or deleted.
@MainActor
@Observable
final class ClientFileViewModel: Identifiable {
    let id = UUID()
    var draft: ClientFileDraft
    private(set) var isSaving = false
    private(set) var isPreparingDocument = false
    private(set) var errorMessage: String?
    private(set) var didSave = false
    var isConfirmingDelete = false

    let clientID: UUID
    /// The file being opened, nil for a new one.
    let existing: ClientFile?
    let kinds: [ClientFileKind]
    let visits: [TreatmentRecord]
    private let repository: any ClientFileRepository
    private let preparer: PaperDocumentPreparer
    private let toasts: ToastService?
    private let initialDraft: ClientFileDraft
    /// Made once, so saving again after a failure updates the same file instead of adding a second one.
    private let fileID: UUID

    init(
        clientID: UUID,
        existing: ClientFile? = nil,
        repository: any ClientFileRepository,
        kinds: [ClientFileKind],
        visits: [TreatmentRecord] = [],
        photos: any PhotoProcessing = ImageIOPhotoProcessing(),
        files: any ConsentDocumentReading = SystemConsentDocumentReader(),
        combiner: any ScannedPagesCombining = PDFScannedPagesCombiner(),
        toasts: ToastService? = nil,
        now: @Sendable () -> Date = { Date() },
        makeID: @Sendable () -> UUID = { UUID() }
    ) {
        self.clientID = clientID
        self.existing = existing
        self.repository = repository
        self.kinds = kinds
        self.visits = visits
        self.preparer = PaperDocumentPreparer(photos: photos, files: files, combiner: combiner)
        self.toasts = toasts
        self.fileID = existing?.id ?? makeID()
        let draft = existing.map(ClientFileDraft.init(editing:)) ?? ClientFileDraft(date: now())
        self.draft = draft
        self.initialDraft = draft
    }

    // MARK: - What the sheet shows

    var isEditing: Bool { existing != nil }

    var allowedFileTypes: [UTType] { preparer.allowedFileTypes }

    var canSave: Bool { !isSaving && !isPreparingDocument && ClientFileRules.canSave(draft) && hasChanges }

    var hasChanges: Bool { !didSave && draft != initialDraft }

    /// "Exam" or "Report": tapping the chip she has on takes it off.
    func choose(_ kind: ClientFileKind) {
        draft.kindID = draft.kindID == kind.id ? nil : kind.id
    }

    // MARK: - Document

    func attachPhoto(_ source: Data) async {
        await attach { try await preparer.photo(source) }
    }

    func attachFile(_ outcome: Result<URL, any Error>) async {
        guard case .success(let url) = outcome else { return documentUnavailable() }
        await attach { try await preparer.file(at: url) }
    }

    func attachScan(_ pages: [Data]) async {
        guard !pages.isEmpty else { return }
        await attach { try await preparer.scan(pages) }
    }

    func removeDocument() {
        draft.document = nil
    }

    func documentUnavailable() {
        toasts?.show(HealthToast.fileFailed.text, kind: HealthToast.fileFailed.kind)
    }

    private func attach(_ prepare: () async throws -> ConsentDocument) async {
        guard !isPreparingDocument else { return }
        isPreparingDocument = true
        errorMessage = nil
        defer { isPreparingDocument = false }
        do {
            draft.document = try await prepare()
        } catch ConsentDocumentError.tooLarge {
            errorMessage = String(interface: LocalizedStringResource("consent.document.tooLarge"))
        } catch {
            errorMessage = String(interface: LocalizedStringResource("consent.document.error"))
        }
    }

    // MARK: - Saving

    func save() {
        Task { await saveAsync() }
    }

    func saveAsync() async {
        guard canSave, let file = ClientFileRules.file(
            from: draft, kinds: kinds, clientID: clientID, id: fileID, existing: existing
        ) else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            try await repository.save(file)
            toasts?.showOnReturn(HealthToast.saved.text)
            didSave = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("health.error.save"))
        }
    }

    func delete() {
        Task { await deleteAsync() }
    }

    func deleteAsync() async {
        guard let existing, !isSaving else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            try await repository.deleteClientFile(id: existing.id)
            toasts?.showOnReturn(HealthToast.deleted.text)
            didSave = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("health.error.save"))
        }
    }
}
