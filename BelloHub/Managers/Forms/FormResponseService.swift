//
//  FormResponseService.swift
//  BelloHub
//

import Foundation
import Observation

/// The one owner of what she has and has not reviewed (D133): the Clients list, the record's news line, the forms
/// library, a form's page and the answer itself all read it here, so they always agree. The answers stay in the vault;
/// in memory are only the ones waiting for her and how many each form received. The consents signed by link she has
/// not opened yet are kept here too (D231), so Alerts, the link's status and Home read them from the same place.
@MainActor
@Observable
final class FormResponseService {
    /// Answers to her own forms she has not reviewed yet, any client, newest first.
    private(set) var newResponses: [FormResponse] = []
    /// Consents signed by link she has not opened yet (D231), any client, newest first.
    private(set) var newConsents: [ConsentToReview] = []
    /// Answers received per form. Nil when they could not be counted: never shown as zero.
    private(set) var counts: [UUID: Int]?
    /// The last reading of the counts, or of what waits for her, failed: the library says so, with Try again.
    private(set) var countsFailed = false
    private(set) var hasLoaded = false
    /// Changes with every answer kept or reviewed, so a screen that shows answers knows to read them again.
    private(set) var revision = 0

    @ObservationIgnored private let source: @MainActor () -> (any ClientRecordRepository)?
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    /// Changes with every lock or sign-out, so a reading that began before it brings nothing back.
    @ObservationIgnored private var generation = 0

    init(vault: VaultService, now: @escaping @Sendable () -> Date = { Date() }) {
        source = { vault.repository }
        self.now = now
    }

    init(
        source: @escaping @MainActor () -> (any ClientRecordRepository)?,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.source = source
        self.now = now
    }

    // MARK: - Reading

    /// Reads the waiting answers and the counts. Each failure keeps what was shown (a locked vault must not blank a
    /// record), and a count that was never read stays unknown.
    func load() async {
        // Two callers share one reading, and one that starts during it waits for a fresh one.
        let previous = loadTask
        let started = generation
        let task = Task { [weak self] in
            await previous?.value
            await self?.read(started)
        }
        loadTask = task
        await task.value
        if loadTask == task { loadTask = nil }
    }

    /// Fire-and-forget, for a new answer that arrived (`MailboxService`) and for the app coming back.
    func reload() {
        Task { await load() }
    }

    /// Every answer to one form, newest first.
    func responses(toForm formID: UUID) async throws -> [FormResponse] {
        try await repository().formResponses(toForm: formID)
    }

    /// Every answer of one client, newest first.
    func responses(of clientID: UUID) async throws -> [FormResponse] {
        try await repository().formResponses(for: clientID)
    }

    /// Answers received, nil when unknown. A form with none counts zero only when the counts were read.
    func count(for formID: UUID) -> Int? {
        counts.map { $0[formID] ?? 0 }
    }

    /// How many of a form's answers wait for her.
    func newCount(for formID: UUID) -> Int {
        newResponses.count { $0.formID == formID }
    }

    // MARK: - Writing

    /// Finishes (or later edits) the review of an answer she opened as `base`, and returns it as stored now. `office`,
    /// when given, is what she filled in for the form's block only she fills (D214); nil leaves it as it is.
    func review(
        _ base: FormResponse, note: String, decision: FormReviewDecision, office: [FormAnswer]? = nil
    ) async throws -> FormResponse {
        #if DEBUG
        try FormUITestFailure.review.throwIfAsked()
        #endif
        let edited = FormReviewRules.reviewed(base, note: note, decision: decision, now: now(), office: office)
        let stored = try await repository().update(edited, basedOn: base)
        noteStored(stored)
        return stored
    }

    /// She opened the answer (P6, D231): it counts as reviewed, so it leaves "To review" and Alerts' "Answers to
    /// review". Returns the answer as stored now; one already reviewed is returned as it is, without a write.
    func markOpened(_ response: FormResponse) async throws -> FormResponse {
        let opened = FormReviewRules.opened(response, now: now())
        guard opened != response else { return response }
        let stored = try await repository().update(opened, basedOn: response)
        noteStored(stored)
        return stored
    }

    /// She opened the signed copy of a consent signed by link (D231): it is kept, so it leaves "To review" and Alerts'
    /// "Answers to review". One already seen, or signed in front of her, is left as it is, without a write.
    func markSeen(_ consent: ConsentRecord) async throws {
        guard ConsentReviewRules.needsReview(consent) else { return }
        try await repository().save(ConsentReviewRules.opened(consent, now: now()))
        newConsents.removeAll { $0.id == consent.id }
        revision += 1
    }

    /// Writes one of the client's fields and its trail on the answer, both or neither.
    func apply(_ update: FormFieldUpdate, to response: FormResponse) async throws -> FormFieldUpdateOutcome {
        #if DEBUG
        try FormUITestFailure.update.throwIfAsked()
        #endif
        let outcome = try await repository().apply(update, clientID: response.clientID, responseID: response.id)
        noteStored(outcome.response)
        return outcome
    }

    /// Lock or sign-out: nothing stays in memory.
    func clear() {
        generation += 1
        loadTask = nil
        newResponses = []
        newConsents = []
        counts = nil
        countsFailed = false
        hasLoaded = false
        revision += 1
    }

    // MARK: - Private

    private func repository() throws -> any ClientRecordRepository {
        guard let repository = source() else { throw VaultRepositoryError.unavailable }
        return repository
    }

    private func read(_ started: Int) async {
        guard started == generation else { return }
        let fresh = try? await repository().newFormResponses()
        let consents = try? await repository().consentsToReview()
        let counted = try? await readCounts()
        // Cleared meanwhile (locked or signed out): nothing comes back into memory.
        guard started == generation else { return }
        if let fresh {
            newResponses = fresh
            hasLoaded = true
        }
        // A failed reading keeps the consents shown: a locked vault must not empty Alerts.
        if let consents { newConsents = consents.map(ConsentToReview.init) }
        if let counted { counts = counted }
        countsFailed = counted == nil || fresh == nil
        revision += 1
    }

    private func readCounts() async throws -> [UUID: Int] {
        #if DEBUG
        try FormUITestFailure.counts.throwIfAsked()
        #endif
        return try await repository().formResponseCounts()
    }

    private func noteStored(_ response: FormResponse) {
        if !response.isNew {
            newResponses.removeAll { $0.id == response.id }
        } else if let index = newResponses.firstIndex(where: { $0.id == response.id }) {
            newResponses[index] = response
        }
        revision += 1
    }
}
