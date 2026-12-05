//
//  ClientFormViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the new-client sheet (4.2) and the edit-client screen (4.3), which are one form with two
/// modes. A client is only ever saved through the registration gate (`ClientRegistering.register`, D42): a new one is
/// counted, an edit never is. The rules (validation, normalization, what counts as unsaved) are `ClientFormRules`; the
/// words of its toasts are `ClientFormFeedback` (toasts.md 2.4: an edit pops back, so the toast says what happened).
@MainActor
@Observable
final class ClientFormViewModel {
    enum Mode: Equatable, Sendable {
        case new
        case edit(clientID: UUID)
    }

    /// How the form ended, so the screen that presented it knows where to go next.
    enum Finish: Equatable, Sendable {
        /// A new client was saved and counted: open her profile.
        case registered(UUID)
        case updated(UUID)
        case archived(UUID)
        case restored(UUID)
    }

    let mode: Mode
    /// What the fields edit.
    var draft = ClientFormDraft()
    private(set) var original: Client?
    private(set) var isLoading: Bool
    /// The client being edited is gone (merged away or deleted while the screen was open).
    private(set) var isMissing = false
    /// Turns on after the first tap on Save, so a field she has not reached yet is not scolded.
    private(set) var showsValidation = false
    /// The phones of the last tap on Save: their problem shows until she changes one of them.
    private(set) var judgedPhones: [PhoneFieldValue] = []
    /// The first field with a problem when she tried to save, and how many times: the form brings it on screen and
    /// opens its keyboard.
    private(set) var reveal: (field: ClientFormField, count: Int)?
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    private(set) var finish: Finish?
    /// Another client has this number: nothing was saved, and the form offers to open her.
    private(set) var duplicateClientID: UUID?
    /// The free registrations are used: the paywall sheet is up.
    var showsPaywall = false
    /// The paywall came up for the save she pressed: when it closes with a plan, that save goes on (CLI-13).
    private var savesAfterPaywall = false

    private let registrar: any ClientRegistering
    private let vault: VaultService
    private let profile: ProfileService
    /// The phone fields draw with the form's own rules.
    let rules: ClientFormRules
    private let now: @Sendable () -> Date
    private let makeID: @Sendable () -> UUID
    private let toasts: ToastService?
    /// Whether the outbound queue already waits for the network; nil without a booking server (nothing goes out).
    private let networkWaits: (@MainActor () -> Bool)?
    private let newClientID: UUID
    private var initial = ClientFormDraft()
    /// The number that was refused, in its stored form.
    private var duplicatePhone: String?
    @ObservationIgnored private var lastChecked: (draft: ClientFormDraft, issues: [ClientFormRules.Issue])?

    init(
        mode: Mode,
        registrar: any ClientRegistering,
        vault: VaultService,
        profile: ProfileService,
        phones: any PhoneParsing = JSPhoneEngine.shared,
        toasts: ToastService? = nil,
        networkWaits: (@MainActor () -> Bool)? = nil,
        now: @escaping @Sendable () -> Date = { Date() },
        makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.mode = mode
        self.toasts = toasts
        self.networkWaits = networkWaits
        self.registrar = registrar
        self.vault = vault
        self.profile = profile
        self.rules = ClientFormRules(phones: phones, regionCode: profile.profile?.regionCode)
        self.now = now
        self.makeID = makeID
        self.newClientID = makeID()
        self.isLoading = mode != .new
        initial = rules.newDraft()
        draft = initial
    }

    // MARK: - Derived

    var isNew: Bool { mode == .new }

    /// The registration counter for the limit note.
    var usage: RegistrationUsage { registrar.usage }

    var tags: [Tag] { profile.tags.sorted { ($0.position, $0.name) < ($1.position, $1.name) } }

    var isDirty: Bool { rules.isDirty(draft, comparedTo: initial) }

    /// New clients can always be saved (the form says what is missing); an edit only once something changed.
    var canSave: Bool { !isSaving && !isLoading && (isNew || isDirty) }

    /// Kept for the draft it was asked of: every field asks for its own problem, and each answer reads the number.
    var issues: [ClientFormRules.Issue] {
        let draft = draft
        if let lastChecked, lastChecked.draft == draft { return lastChecked.issues }
        let issues = rules.issues(in: draft, original: original, now: now(), calendar: calendar)
        lastChecked = (draft, issues)
        return issues
    }

    /// The "this number already belongs to someone" notice, while the number is still the one that was refused.
    var duplicateNotice: UUID? {
        guard let duplicateClientID, let duplicatePhone, rules.phone(in: draft) == duplicatePhone else { return nil }
        return duplicateClientID
    }

    /// This year in the Gregorian calendar of the business time zone, for the birthday's year menu: the device's own
    /// calendar may count another era (the Islamic year is 1448).
    var currentYear: Int { calendar.component(.year, from: now()) }

    /// Her name for the labels that mention her ("Stop online booking for Ana"): the first word of the name.
    var firstName: String {
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.split(separator: " ").first.map(String.init) ?? name
    }

    // MARK: - Loading

    /// Edit mode: reads the client and starts the draft from her. Nothing to do for a new client.
    func load() async {
        guard case .edit(let clientID) = mode else { return }
        guard let repository = vault.repository else { return fail() }
        do {
            guard let client = try await repository.client(id: clientID) else {
                isMissing = true
                isLoading = false
                return
            }
            original = client
            lastChecked = nil
            initial = rules.draft(for: client)
            draft = initial
            isLoading = false
        } catch {
            fail()
        }
    }

    /// The counter of the limit note, read from the ledger.
    func refreshUsage() async {
        await registrar.refreshUsage()
    }

    // MARK: - Phone

    /// The confirmation is read in the same country, so it follows a change of it.
    func setPhone(_ value: PhoneFieldValue) {
        draft = rules.setting(phone: value, in: draft)
    }

    // MARK: - Tags

    func toggleTag(_ id: UUID) {
        if let index = draft.tagIDs.firstIndex(of: id) {
            draft.tagIDs.remove(at: index)
        } else {
            draft.tagIDs.append(id)
        }
    }

    /// A tag deleted from the tag list (owner, 2026-11-28). `ProfileService.deleteTag` already took it off the saved
    /// client, so it leaves this form's choice and its starting point alike: the form does not turn dirty for it.
    func tagDeleted(_ id: UUID) {
        draft.tagIDs.removeAll { $0 == id }
        initial.tagIDs.removeAll { $0 == id }
    }

    /// "+ New tag": saves the tag in the business setup and selects it for this client. A name she already has selects
    /// the existing tag instead of making a twin. A failure is a toast (the form stays as it was), not the "could not
    /// load" alert it used to raise (C07).
    func addTag(named name: String) async {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let key = ClientMerger.comparisonKey(trimmed)
        if let existing = profile.tags.first(where: { ClientMerger.comparisonKey($0.name) == key }) {
            if !draft.tagIDs.contains(existing.id) { draft.tagIDs.append(existing.id) }
            return
        }
        guard let repository = vault.repository else { return tagFailed() }
        let position = (profile.tags.map(\.position).max() ?? -1) + 1
        let tag = Tag(
            id: makeID(), name: trimmed, colorToken: ClientFormRules.tagColorToken(forPosition: position),
            position: position
        )
        do {
            try await repository.save(tag)
            await profile.load()
            guard profile.tags.contains(where: { $0.id == tag.id }) else { return tagFailed() }
            draft.tagIDs.append(tag.id)
        } catch {
            tagFailed()
        }
    }

    // MARK: - Saving

    /// Fire-and-forget entry point for the Save button (CLAUDE.md section 2).
    func save() {
        Task { await saveAsync() }
    }

    func saveAsync() async {
        await persist(archiving: nil)
    }

    /// Archives the client (or brings her back) together with whatever is in the form.
    func setArchived(_ archived: Bool) {
        Task { await persist(archiving: archived) }
    }

    func setArchivedAsync(_ archived: Bool) async {
        await persist(archiving: archived)
    }

    func dismissError() {
        errorMessage = nil
    }

    /// The paywall closed (CLI-13). With a plan bought there, the save she started goes on by itself and her profile
    /// opens; closed without one, the form stays as she left it and the paywall does not come back on its own.
    func paywallClosed() {
        Task { await paywallClosedAsync() }
    }

    func paywallClosedAsync() async {
        guard savesAfterPaywall else { return }
        savesAfterPaywall = false
        await registrar.refreshUsage()
        // Closed with still no plan: say so, or Save looks like it did nothing (C06). The form stays as she left it.
        guard !(await registrar.needsPlanForNewClient()) else {
            toasts?.show(.notAdded)
            return
        }
        await persist(archiving: nil, opensPaywall: false)
    }

    // MARK: - Private

    private func persist(archiving archived: Bool?, opensPaywall: Bool = true) async {
        guard !isSaving else { return }
        showsValidation = true
        // "Try again" asks again: what was kept can be an answer of when the engine could not be loaded.
        lastChecked = nil
        draft = rules.refreshed(draft)
        judgedPhones = [draft.phone, draft.confirmPhone]
        guard let client = clientToSave(archiving: archived) else {
            // Archive and Restore close their dialog before saving: without a word, a field with a problem higher up
            // made them do nothing at all (CLI-11). Save needs none, the fields say what is wrong.
            reportInvalidFields(archiving: archived)
            revealFirstIssue()
            return
        }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            // The gate reads a client with her own id as an edit, so it never notices that she was given another
            // client's number: that clash is caught here, before anything is saved. Only a number she changed: two
            // clients can share one already, and both can still be edited.
            if !isNew, client.phoneE164 != original?.phoneE164,
               let owner = try await otherOwner(ofPhoneIn: client) {
                duplicateClientID = owner
                duplicatePhone = client.phoneE164
                return
            }
            switch try await registrar.register(client) {
            case .registered:
                finish = .registered(client.id)
            case .updated:
                let ending = finishAfterUpdate(of: client, archiving: archived)
                toastAfterUpdate(ending, saved: client)
                finish = ending
            case .duplicate(let existingID):
                duplicateClientID = existingID
                duplicatePhone = client.phoneE164
            case .needsSubscription:
                guard opensPaywall else { return }
                savesAfterPaywall = true
                showsPaywall = true
            }
        } catch {
            errorMessage = String(interface: LocalizedStringResource("clientForm.error.save"))
        }
    }

    private func revealFirstIssue() {
        guard let first = issues.first else { return }
        reveal = (ClientFormField(first), (reveal?.count ?? 0) + 1)
    }

    /// The other client who already has this client's number, by `ClientDuplicateRules`.
    private func otherOwner(ofPhoneIn client: Client) async throws -> UUID? {
        guard let repository = vault.repository else { return nil }
        let others = try await repository.allClients().filter { $0.id != client.id }
        return ClientDuplicateRules.existing(matching: client, in: others)?.id
    }

    private func clientToSave(archiving archived: Bool?) -> Client? {
        let calendar = calendar
        switch mode {
        case .new:
            return rules.newClient(from: draft, id: newClientID, now: now(), calendar: calendar)
        case .edit:
            guard let original, var client = rules.updated(original, from: draft, now: now(), calendar: calendar)
            else { return nil }
            if let archived { client.isArchived = archived }
            return client
        }
    }

    private func finishAfterUpdate(of client: Client, archiving archived: Bool?) -> Finish {
        switch archived {
        case true?: .archived(client.id)
        case false?: .restored(client.id)
        case nil: .updated(client.id)
        }
    }

    private func fail() {
        isLoading = false
        errorMessage = String(interface: LocalizedStringResource("clientForm.error.load"))
    }

    /// The business time zone decides which year is "this year" for a birthday (docs/07 section 2.4).
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return calendar
    }
}

// MARK: - Toasts

extension ClientFormViewModel {
    /// An edit's fields can be scrolled out of view: the toast points at them (C08). Without the service, Archive and
    /// Restore keep their alert.
    private func reportInvalidFields(archiving archived: Bool?) {
        if let toasts, !isNew {
            toasts.show(.checkFields)
        } else if archived != nil {
            errorMessage = String(interface: LocalizedStringResource("clientForm.error.fixFields"))
        }
    }

    private func tagFailed() {
        guard let toasts else { return fail() }
        toasts.show(.tagFailed)
    }

    /// The edit screen pops back as the toast shows. Archive offers Undo (6 s; Restore in Archived stays after it),
    /// which saves her back with the same form; the Undo's own result is only a restore.
    private func toastAfterUpdate(_ ending: Finish, saved client: Client) {
        guard let toasts, let original else { return }
        switch ending {
        case .archived:
            // A strong capture on purpose: the edit screen (and its weak references) is gone by the time she taps
            // Undo; the toast's `clear()` drops the closure, so the model never outlives the toast.
            toasts.show(.archived, action: ToastAction(.undo) { self.undoArchive() })
        case .restored:
            toasts.show(.restored)
        case .updated, .registered:
            toasts.show(ClientFormFeedback.afterUpdate(
                from: original, to: client, networkWaits: networkWaits.map { $0() }
            ))
        }
    }

    /// Undo of Archive: the same save with the switch back, said as an undo (`FeedbackKind.undone`).
    private func undoArchive() {
        Task {
            guard let client = clientToSave(archiving: false) else { return }
            do {
                guard case .updated = try await registrar.register(client) else {
                    throw VaultRepositoryError.unavailable
                }
                toasts?.show(ClientFormFeedback.restored.text, feedback: .undone)
            } catch {
                toasts?.show(.restoreFailed)
            }
        }
    }
}
