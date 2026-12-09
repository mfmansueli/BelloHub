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
    /// A field update that wrote nothing.
    enum FieldFailure: Equatable {
        /// The vault refused: neither the field nor the answer changed.
        case notSaved
        /// The field says something else now: the sheet shows the new value to check again.
        case changedMeanwhile
    }

    /// The answer that comes after this one.
    struct Next: Equatable {
        let clientID: UUID
        let responseID: UUID
        let clientName: String
    }

    /// An answer she may compare with: its day and its points (the first score's; nil with no points).
    struct Candidate: Identifiable, Equatable {
        let id: UUID
        let date: Date
        let points: Int?
    }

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
    /// Why the last field update wrote nothing; the update sheet says it and keeps what she chose.
    private(set) var fieldFailure: FieldFailure?
    /// The note was just saved on an answer already reviewed: the screen says so until she writes again.
    private(set) var noteSaved = false
    /// The last field she kept from this answer: the screen says where it is now.
    private(set) var remembered: RecordFieldEntry?
    var note = "" { didSet { if note != oldValue { noteSaved = false } } }
    /// What she fills in for the form's block only she fills (D214), by question; kept with the review.
    var office: [UUID: FormAnswerValue] = [:]

    /// The questions whose answers she kept while the screen was open.
    private(set) var keptQuestionIDs: Set<UUID> = []
    /// The newest answer that waits for her after this one, of any form and any client.
    private(set) var next: Next?
    /// The answer she chose to compare with; nil is the newest one that can be compared.
    var comparedID: UUID?

    /// The client's answers, for the comparison.
    private var answers: [FormResponse] = []
    private var comparable: [(response: FormResponse, form: CustomForm)] = []
    private let vault: VaultService
    private let forms: FormsService
    private let profile: ProfileService
    private let responses: FormResponseService
    /// The update she confirmed and that has not been written yet: trying again is the same operation.
    private var pendingUpdate: FormFieldUpdate?
    private let toasts: ToastService?
    private let now: @Sendable () -> Date

    init(
        clientID: UUID, responseID: UUID, vault: VaultService, forms: FormsService, profile: ProfileService,
        responses: FormResponseService? = nil, toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.clientID = clientID
        self.responseID = responseID
        self.vault = vault
        self.forms = forms
        self.profile = profile
        self.responses = responses ?? FormResponseService(vault: vault, now: now)
        self.toasts = toasts
        self.now = now
    }

    // MARK: - Derived

    var isNew: Bool { response?.isNew ?? true }

    /// Why there is no comparison; nil when there is one.
    var comparisonGap: FormComparisonGap? {
        if previous != nil { return nil }
        if skipsMissingVersion { return .missingVersion }
        return hasEarlier ? .otherQuestions : .firstAnswer
    }

    /// What "Compare with" offers, the newest first.
    var candidates: [Candidate] {
        comparable.map { item in
            Candidate(
                id: item.response.id, date: item.response.submittedAt,
                points: FormScoring.score(item.form, answers: item.response.answers).indicators.first?.points
            )
        }
    }

    /// The answer she compares with now.
    var chosenCandidateID: UUID? { previous?.response.id }

    /// The form to set points up on, as it is now; nil when the screen offers nothing (`FormPointsOffer`).
    var formWithoutPoints: CustomForm? {
        form.flatMap {
            FormPointsOffer.form(answered: $0, current: forms.form($0.formID), access: forms.currentAccess)
        }
    }

    /// A note she wrote and has not saved.
    var hasUnsavedNote: Bool {
        let written = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return response != nil && written != (response?.note ?? "")
    }

    /// The questions of her own block in this answer's form version (D214); empty for most forms.
    var officeQuestions: [CustomFormQuestion] { form.map(FormOfficeAnswers.questions) ?? [] }

    /// Something she filled in her block and has not saved.
    var hasUnsavedOffice: Bool {
        guard let response else { return false }
        return FormOfficeAnswers.differs(office, from: response, questions: officeQuestions)
    }

    /// The note or her block changed and is not saved: leaving asks first.
    var hasUnsavedChanges: Bool { hasUnsavedNote || hasUnsavedOffice }

    /// The questions she may keep an answer of, in the form's order.
    var answeredQuestions: [CustomFormQuestion] {
        guard let form, let response else { return [] }
        let answered = Set(response.answers.map(\.questionID))
        return form.questions.filter { answered.contains($0.id) }
    }

    func answer(to questionID: UUID) -> FormAnswerValue? {
        response?.answers.first { $0.questionID == questionID }?.value
    }

    private var previous: (response: FormResponse, form: CustomForm)? {
        comparable.first { $0.response.id == comparedID } ?? comparable.first
    }

    /// An earlier answer to the same form exists, even when nothing in it can be compared.
    private var hasEarlier: Bool {
        response.map { !FormReviewRules.earlier(of: $0, among: answers).isEmpty } ?? false
    }

    /// A more recent earlier answer is left out: its version is not on this iPhone.
    private var skipsMissingVersion: Bool {
        guard let response else { return false }
        return FormReviewRules.skipsMissingVersion(
            of: response, compared: previous?.response, among: answers
        ) { [forms] in forms.version($1, of: $0) }
    }

    /// What the screen shows, in the reader's words.
    func content(words: FormReviewContent.Words) -> FormReviewContent? {
        guard let response, let form else { return nil }
        return FormReviewContent.make(
            response: response, form: form, previous: previous, skipsMissingVersion: skipsMissingVersion, words: words
        )
    }

    /// The fields she can update from this answer: her client fields (MORE-1, D130) with what this client has now. A
    /// field switched off or deleted keeps what it says and is not offered: it is no longer asked.
    var fieldRows: [ClientFieldRows.Row] {
        guard let client else { return [] }
        return ClientFieldRows.rows(
            client: client, template: profile.template, professions: profile.profile?.professions ?? []
        )
        .filter { $0.setting != nil }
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
            let answers = try await responses.responses(of: clientID)
            guard let found = answers.first(where: { $0.id == responseID }) else { return fail() }
            await readMissingVersions(of: found, among: answers)
            guard let version = forms.version(found.version, of: found.formID),
                  let owner = try await repository.client(id: clientID) else { return fail() }
            let hadUnsavedNote = hasUnsavedNote
            let hadUnsavedOffice = hasUnsavedOffice
            // Opening it is reviewing it (P6, D231): it leaves "To review" and its Alert. A failed write leaves it
            // new; she still reads it, and the next opening tries again.
            let seen = (try? await responses.markOpened(found)) ?? found
            response = seen
            form = version
            client = owner
            self.answers = answers
            comparable = FormReviewRules.comparable(with: found, form: version, among: answers) { [forms] in
                forms.version($1, of: $0)
            }
            // What she is writing stays when the answer is read again.
            if !hadUnsavedNote { note = seen.note ?? "" }
            if !hadUnsavedOffice { office = FormOfficeAnswers.values(of: seen) }
            errorMessage = nil
            await loadNext()
        } catch {
            fail()
        }
    }

    // MARK: - Actions

    /// "Finish review" (new) or "Save note" (reviewed): keeps the note; the first time it takes the answer out of
    /// "Para ver" everywhere. She stays on the answer.
    func finish() {
        Task { await finishAsync() }
    }

    func finishAsync() async {
        guard let response, !isSaving else { return }
        let wasNew = response.isNew
        let written = note
        let filled = office
        let officeAnswers = FormOfficeAnswers.answers(filled, questions: officeQuestions)
        isSaving = true
        defer { isSaving = false }
        do {
            let stored = try await responses.review(
                response, note: written, decision: response.decision ?? .historyOnly,
                office: officeQuestions.isEmpty ? nil : officeAnswers
            )
            self.response = stored
            // What she went on writing during the save stays, as a note not saved yet.
            if note == written { note = stored.note ?? "" }
            if office == filled { office = FormOfficeAnswers.values(of: stored) }
        } catch {
            saveFailed = true
            return
        }
        saveFailed = false
        await loadNext()
        if wasNew {
            toasts?.show(String(interface: LocalizedStringResource("formReview.toast.reviewed")))
        } else {
            noteSaved = !hasUnsavedNote
        }
    }

    /// Writes `value` into one of her client fields and records the change on the answer, with what it said before:
    /// one write, both or neither. False when nothing was written (`fieldFailure` says why).
    @discardableResult
    func updateField(_ row: ClientFieldRows.Row, value: String, questionID: UUID? = nil) async -> Bool {
        guard let response, !isSaving else { return false }
        let entry = ClientFieldRows.entry(for: row, value: value)
        guard let made = FormReviewRules.update(
            before: row.entry, after: entry, now: now(), operationID: UUID()
        ) else { return false }
        // The same change tried again is the same operation, so it can never be written twice.
        let retried = pendingUpdate.flatMap { $0.before == made.before && $0.after == made.after ? $0 : nil }
        let update = retried ?? made
        pendingUpdate = update
        isSaving = true
        defer { isSaving = false }
        do {
            let outcome = try await responses.apply(update, to: response)
            client = outcome.client
            self.response = outcome.response
        } catch FormFieldUpdateError.changedMeanwhile {
            pendingUpdate = nil
            await reloadClient()
            fieldFailure = .changedMeanwhile
            return false
        } catch {
            fieldFailure = .notSaved
            return false
        }
        pendingUpdate = nil
        remembered = update.after
        if let questionID { keptQuestionIDs.insert(questionID) }
        fieldFailure = nil
        return true
    }

    /// She changed something in the update sheet, or closed it: the failure no longer describes what she sees.
    func dismissFieldFailure() {
        fieldFailure = nil
    }

    func dismissSaveFailure() {
        saveFailed = false
    }

    // MARK: - Private

    /// A version her other iPhone made may have arrived after the forms were read: without this, Try again could never
    /// find it.
    private func readMissingVersions(of response: FormResponse, among answers: [FormResponse]) async {
        let needed = [response] + FormReviewRules.earlier(of: response, among: answers)
        guard needed.contains(where: { forms.version($0.version, of: $0.formID) == nil }) else { return }
        try? await forms.load()
    }

    /// Best effort: with no client to name, the bar offers nothing.
    private func loadNext() async {
        guard let waiting = FormReviewRules.next(after: responseID, among: responses.newResponses),
              let owner = try? await vault.repository?.client(id: waiting.clientID) else { return next = nil }
        next = Next(clientID: waiting.clientID, responseID: waiting.id, clientName: owner.name)
    }

    private func reloadClient() async {
        guard let stored = try? await vault.repository?.client(id: clientID) else { return }
        client = stored
    }

    private func fail() {
        isLoading = false
        errorMessage = String(interface: LocalizedStringResource("formReview.error.load"))
    }
}
