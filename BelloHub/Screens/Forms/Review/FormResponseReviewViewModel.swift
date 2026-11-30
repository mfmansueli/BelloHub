//
//  FormResponseReviewViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the review of one answer to one of her forms (FORMS-C, D133): it reads the answer, the
/// version it was given on, the client's other answers (for the comparison) and the client (for the field update),
/// keeps her note and decision, finishes the review and updates a record field with its trail. Nothing here asks for
/// Pro: reading answers and results is never locked (D121).
@MainActor
@Observable
final class FormResponseReviewViewModel {
    let clientID: UUID
    let responseID: UUID

    private(set) var response: FormResponse?
    private(set) var form: CustomForm?
    private(set) var client: Client?
    private(set) var isLoading = true
    private(set) var isSaving = false
    /// The answer, its form version or the vault could not be read: the screen says so, with Try again.
    private(set) var errorMessage: String?
    /// The last save did not reach the vault: the screen says so and keeps what she wrote.
    private(set) var saveFailed = false
    /// The review was finished: the screen goes back to the record.
    private(set) var didFinish = false
    var note = ""
    var decision: FormReviewDecision = .historyOnly

    private var previous: (response: FormResponse, form: CustomForm)?
    private let vault: VaultService
    private let forms: FormsService
    private let profile: ProfileService
    private let formLinks: FormLinkService?
    private let toasts: ToastService?
    private let now: @Sendable () -> Date

    init(
        clientID: UUID, responseID: UUID, vault: VaultService, forms: FormsService, profile: ProfileService,
        formLinks: FormLinkService? = nil, toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.clientID = clientID
        self.responseID = responseID
        self.vault = vault
        self.forms = forms
        self.profile = profile
        self.formLinks = formLinks
        self.toasts = toasts
        self.now = now
    }

    // MARK: - Derived

    var isNew: Bool { response?.isNew ?? true }

    /// What the screen shows, in the reader's words.
    func content(words: FormReviewContent.Words) -> FormReviewContent? {
        guard let response, let form else { return nil }
        return FormReviewContent.make(response: response, form: form, previous: previous, words: words)
    }

    /// The fields she can update from this answer: her client fields (MORE-1, D130) with what this client has now.
    var fieldRows: [ClientFieldRows.Row] {
        guard let client else { return [] }
        return ClientFieldRows.rows(
            client: client, template: profile.template, professions: profile.profile?.professions ?? []
        )
    }

    /// The fields updated from this answer, oldest first.
    var fieldUpdates: [FormFieldUpdate] { response?.fieldUpdates ?? [] }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard let repository = vault.repository else { return fail() }
        isLoading = true
        defer { isLoading = false }
        do {
            if !forms.hasLoaded { try? await forms.load() }
            let answers = try await repository.formResponses(for: clientID)
            guard let found = answers.first(where: { $0.id == responseID }),
                  let version = forms.version(found.version, of: found.formID),
                  let owner = try await repository.client(id: clientID) else { return fail() }
            response = found
            form = version
            client = owner
            previous = FormReviewRules.previousCompatible(of: found, form: version, among: answers) { [forms] in
                forms.version($1, of: $0)
            }
            note = found.note ?? ""
            decision = found.decision ?? .historyOnly
            errorMessage = nil
        } catch {
            fail()
        }
    }

    // MARK: - Actions

    /// "Finish review" (new) or "Save note" (reviewed): keeps the note and decision; the first time it takes the
    /// answer out of "Para ver".
    func finish() {
        Task { await finishAsync() }
    }

    func finishAsync() async {
        guard let response, let repository = vault.repository, !isSaving else { return }
        let wasNew = response.isNew
        let reviewed = FormReviewRules.reviewed(response, note: note, decision: decision, now: now())
        isSaving = true
        defer { isSaving = false }
        do {
            try await repository.update(reviewed)
        } catch {
            saveFailed = true
            return
        }
        self.response = reviewed
        saveFailed = false
        formLinks?.reload()
        let toast: LocalizedStringResource = wasNew ? "formReview.toast.reviewed" : "formReview.toast.noteSaved"
        toasts?.show(String(interface: toast))
        didFinish = true
    }

    /// Writes `value` into one of her client fields and records the change on the answer, with what it said before.
    /// The client is saved first: the trail only says what the record really says. False when nothing was saved.
    @discardableResult
    func updateField(_ row: ClientFieldRows.Row, value: String) async -> Bool {
        guard let response, var updatedClient = client, let repository = vault.repository, !isSaving else {
            return false
        }
        let entry = ClientFieldRows.entry(for: row, value: value)
        guard let update = FormReviewRules.update(before: row.entry, after: entry, now: now()) else { return false }
        isSaving = true
        defer { isSaving = false }
        updatedClient.fieldEntries = ClientFieldRows.updating(updatedClient.fieldEntries, with: update.after)
        let recorded = FormReviewRules.recording(update, on: response)
        do {
            _ = try await repository.save(updatedClient)
            client = updatedClient
            try await repository.update(recorded)
        } catch {
            saveFailed = true
            return false
        }
        self.response = recorded
        decision = .updateField
        saveFailed = false
        return true
    }

    func dismissSaveFailure() {
        saveFailed = false
    }

    // MARK: - Private

    private func fail() {
        isLoading = false
        errorMessage = String(interface: LocalizedStringResource("formReview.error.load"))
    }
}
