//
//  RecordTemplateViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Record fields screen (6.13): the fields of one profession switched on and off, the fields
/// she adds herself, and the intake items. Every change is saved as soon as she makes it, through `ProfileService`,
/// so there is no "Save changes" to forget and nothing is lost when she goes back.
///
/// The screen edits a working copy so a switch moves at once; the copy is written in order, and if a write fails it
/// is replaced by what the vault holds and the error is shown. Rules are in `RecordTemplateEditor`.
@MainActor
@Observable
final class RecordTemplateViewModel {
    /// What the screen shows: the stored template topped up with anything the catalog adds
    /// (`RecordTemplateEditor.completed`).
    private(set) var template: RecordTemplate
    private(set) var isLoading = false
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    /// Her services could not be read, so "ask this field only for…" is hidden; the screen says so with a retry (S51).
    private(set) var servicesErrorMessage: String?
    private(set) var catalog: ProfessionCatalog
    /// Her active services, for "ask this field only for…". Empty until they are read: the choice is hidden.
    private(set) var services: [Service] = []
    /// Her switched-off services: a field narrowed to one keeps it (FT-03), so the sheet and the summary still name it.
    private(set) var switchedOffServices: [Service] = []

    private var chosenProfession: ProfessionID?
    private var lastWrite: Task<Bool, Never>?
    /// The last template the vault is known to hold, so a write that has nothing new to say is skipped.
    private var stored: RecordTemplate

    private let profile: ProfileService
    private let serviceSource: (any AgendaRepository)?
    /// What she just did, said once (docs/plans/toasts.md S50-S54); nil in previews and in tests that do not look.
    private let toasts: ToastService?
    private let now: @Sendable () -> Date
    private let makeID: @Sendable () -> UUID

    init(
        profile: ProfileService,
        catalog: ProfessionCatalog,
        services: (any AgendaRepository)? = nil,
        toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() },
        makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.profile = profile
        self.serviceSource = services
        self.toasts = toasts
        self.catalog = catalog
        self.now = now
        self.makeID = makeID
        let initial = Self.completed(profile: profile, catalog: catalog, now: now())
        self.template = initial
        self.stored = initial
    }

    // MARK: - Reading

    /// The professions she has, in the order she chose them.
    var professions: [ProfessionID] { profile.profile?.professions ?? [] }

    /// The profession whose fields are on screen: her pick, or the first one she has.
    var selectedProfession: ProfessionID? {
        chosenProfession.flatMap { professions.contains($0) ? $0 : nil } ?? professions.first
    }

    /// What she calls the people she serves, for the line under the title.
    var clientTerm: ClientTerm { profile.clientTerm }

    func professionName(_ profession: ProfessionID) -> String {
        catalog.entry(for: profession)?.name ?? ""
    }

    func standardFields(for profession: ProfessionID) -> [RecordFieldSetting] {
        RecordTemplateEditor.standardFields(in: template, for: profession)
    }

    func customFields(for profession: ProfessionID) -> [RecordFieldSetting] {
        RecordTemplateEditor.customFields(in: template, for: profession)
    }

    /// The catalog of another interface language: the standard fields take its names at once (her own fields keep
    /// hers).
    func useCatalog(_ other: ProfessionCatalog) {
        catalog = other
    }

    /// The name to show for a field: her own for a custom field, the catalog's in the interface language otherwise. A
    /// field the catalog no longer lists shows its key rather than disappearing.
    func name(of field: RecordFieldSetting) -> String {
        if let custom = field.customName { return custom }
        return catalog.entry(for: field.profession)?.fields.first { $0.key == field.key }?.name ?? field.key
    }

    func isIntakeOn(_ item: IntakeItem, for profession: ProfessionID) -> Bool {
        template.isIntakeOn(item, for: profession)
    }

    /// Fields switched on and in total for a profession, for "7 of 8 on".
    func counts(for profession: ProfessionID) -> (on: Int, total: Int) {
        template.fieldCounts(for: [profession])
    }

    /// Whether she can still add a field of her own to the profession.
    func canAddField(for profession: ProfessionID) -> Bool {
        customFields(for: profession).count < RecordTemplateEditor.maximumCustomFields
    }

    /// The first thing wrong with a draft for the selected profession (nil when it can be saved), for the sheet to show
    /// while she types.
    func issue(in draft: RecordFieldDraft, editing key: String? = nil) -> RecordFieldIssue? {
        guard let scope = selectedScope else { return .notFound }
        return RecordTemplateEditor.issue(in: draft, template: template, scope: scope, editing: key)
    }

    // MARK: - Loading

    /// Entry point for appearing; `loadAsync()` is what `.refreshable` and tests await.
    func load() {
        Task { await loadAsync() }
    }

    /// Reads the template again, in case another screen or device changed it. Skipped while a write is in flight, so a
    /// stale read never undoes a switch she just made.
    func loadAsync() async {
        guard !isLoading, lastWrite == nil else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await profile.reloadTemplate()
            await loadServices()
            let fresh = Self.completed(profile: profile, catalog: catalog, now: now())
            template = fresh
            stored = fresh
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "recordTemplate.error.load",
                defaultValue: "We could not read your record fields. Check that your iPhone is unlocked and try again."
            ))
        }
    }

    func dismissError() {
        errorMessage = nil
    }

    /// Entry point for the services notice's retry.
    func reloadServices() {
        Task { await loadServices() }
    }

    /// Her services, for "ask this field only for…". A failed read used to leave the list empty in silence, which hid
    /// the choice as if she had no services (S51); it keeps what was read before and says so instead.
    func loadServices() async {
        guard let serviceSource else { return }
        do {
            let allServices = try await serviceSource.services()
            services = allServices.filter(\.isActive)
            switchedOffServices = allServices.filter { !$0.isActive }
            servicesErrorMessage = nil
        } catch {
            servicesErrorMessage = String(interface: LocalizedStringResource(
                "recordTemplate.error.services",
                defaultValue: """
                    We could not read your services, so a field cannot be limited to some of them right now. Try again.
                    """
            ))
        }
    }

    // MARK: - Editing

    func select(_ profession: ProfessionID) {
        chosenProfession = profession
    }

    /// A catalog field or one of hers switched on or off. Switching off only stops it being asked: what saved
    /// treatment records hold for it stays.
    func setField(_ key: String, on: Bool) {
        guard let profession = selectedProfession else { return }
        change { [now] in RecordTemplateEditor.setting(key, on: on, for: profession, in: $0, now: now()) }
    }

    /// Every field switched on for the selected profession, hers and the catalog's, in the form's order.
    func enabledFields(for profession: ProfessionID) -> [RecordFieldSetting] {
        template.fields(for: profession).filter(\.isOn)
    }

    func setRequired(_ key: String, _ required: Bool) {
        guard let profession = selectedProfession else { return }
        change { [now] in
            RecordTemplateEditor.settingRequired(key, required: required, for: profession, in: $0, now: now())
        }
    }

    func setServices(_ key: String, _ serviceIDs: [UUID]) {
        guard let profession = selectedProfession else { return }
        change { [now] in
            RecordTemplateEditor.settingServices(key, serviceIDs: serviceIDs, for: profession, in: $0, now: now())
        }
    }

    /// "Only for Brow lamination, Lash lift", or nil when the field is asked for every service. Services that no
    /// longer exist are not named; switched-off ones are, since they still narrow the field (FT-03).
    func servicesSummary(of field: RecordFieldSetting) -> String? {
        let known = services + switchedOffServices
        let names = field.serviceIDs.compactMap { id in known.first { $0.id == id }?.name }
        guard !names.isEmpty else { return nil }
        return names.formatted(.list(type: .and, width: .short).locale(InterfaceLocale.current))
    }

    /// The services "Ask this field for…" lists: the active ones, then the switched-off ones the field is set for, so a
    /// save keeps them unless she unticks them (before FT-03 the sheet dropped them in silence).
    func sheetServices(for field: RecordFieldSetting) -> [Service] {
        services + switchedOffServices.filter { field.serviceIDs.contains($0.id) }
    }

    /// The quick answers a catalog field offers on the visit form (`RecordFieldSetting.quickAnswers`).
    func quickAnswers(of field: RecordFieldSetting) -> [String] {
        field.quickAnswers(catalogTags: catalogTags(of: field))
    }

    /// Whether the field's answers are hers rather than the profession's, so Record fields offers to put those back.
    func hasOwnAnswers(_ field: RecordFieldSetting) -> Bool {
        field.kind == .text && (field.replacesCatalogAnswers || !field.options.isEmpty)
            && field.options != catalogTags(of: field)
    }

    /// Keeps only `answers` as the field's quick answers (SET-23: the profession's she does not use, removed).
    func setAnswers(_ key: String, _ answers: [String]) {
        guard let profession = selectedProfession else { return }
        // The sheet closes at once; the toast lands on the list once the vault has the answers (S52).
        change(saying: RecordTemplateToast.answersSaved.message) { [now] in
            RecordTemplateEditor.settingAnswers(key, answers: answers, for: profession, in: $0, now: now())
        }
    }

    /// Puts the profession's quick answers back on the field.
    func restoreAnswers(_ key: String) {
        guard let profession = selectedProfession else { return }
        change(saying: RecordTemplateToast.answersRestored.message) { [now] in
            RecordTemplateEditor.restoringAnswers(key, for: profession, in: $0, now: now())
        }
    }

    /// The profession's suggested answers for a field, from the catalog.
    func catalogTags(of field: RecordFieldSetting) -> [String] {
        catalog.entry(for: field.profession)?.fields.first { $0.key == field.key }?.tags ?? []
    }

    func setIntake(_ item: IntakeItem, on: Bool) {
        guard let profession = selectedProfession else { return }
        change { [now] in RecordTemplateEditor.settingIntake(item, on: on, for: profession, in: $0, now: now()) }
    }

    /// Adds a field of hers to the selected profession. Returns whether it was saved: false when the draft is not
    /// valid (the sheet shows why) or the vault refused the write (the sheet, which stays open, shows the error).
    func addField(_ draft: RecordFieldDraft) async -> Bool {
        guard let scope = selectedScope else { return false }
        let result = RecordTemplateEditor.adding(draft, to: template, scope: scope, makeID: makeID, now: now())
        guard case .success(let updated) = result else { return false }
        errorMessage = nil
        template = updated
        return await persistForm(saying: RecordTemplateToast.fieldSaved.message)
    }

    /// Renames one of her fields or changes its options or unit. Same result as `addField`.
    func updateField(_ key: String, with draft: RecordFieldDraft) async -> Bool {
        guard let scope = selectedScope else { return false }
        let result = RecordTemplateEditor.updating(key, with: draft, in: template, scope: scope, now: now())
        guard case .success(let updated) = result else { return false }
        errorMessage = nil
        template = updated
        return await persistForm(saying: RecordTemplateToast.fieldSaved.message)
    }

    /// Deletes one of her fields. What saved treatment records hold for it is not touched. Confirmed first, so the
    /// toast has no Undo (S53, S54); from the field sheet it lands on the list once the sheet has closed.
    func deleteField(_ key: String) async -> Bool {
        guard let profession = selectedProfession else { return false }
        errorMessage = nil
        template = RecordTemplateEditor.removing(key, for: profession, from: template, now: now())
        return await persistForm(saying: RecordTemplateToast.fieldDeleted.message)
    }

    /// Entry point for the drag handles over her own fields.
    func moveFields(from source: IndexSet, to destination: Int) {
        guard let profession = selectedProfession else { return }
        change { [now] in
            RecordTemplateEditor.movingCustomFields(
                from: source, to: destination, for: profession, in: $0, now: now()
            )
        }
    }
}

// MARK: - Saving

extension RecordTemplateViewModel {
    /// Applies a change to the working copy at once and writes it in the background. A new change clears the error of
    /// the last one that failed; if this one fails too, the error comes back. `message` is said once the vault has it
    /// (only for a change made from a sheet that closed).
    private func change(
        saying message: String? = nil, _ edit: @escaping @MainActor (RecordTemplate) -> RecordTemplate
    ) {
        let updated = edit(template)
        guard updated != template else { return }
        errorMessage = nil
        template = updated
        Task { await finishChange(saying: message, edit) }
    }

    /// The autosave result (S50): the switch already went back to what the vault holds; the toast's Try again makes
    /// the same edit again (same field, same profession, same value), wherever she has scrolled since. Without a toast
    /// service (previews, older tests) the notice at the top of the list says it, as before.
    private func finishChange(
        saying message: String?, _ edit: @escaping @MainActor (RecordTemplate) -> RecordTemplate
    ) async {
        if await persist() {
            if let message { toasts?.showOnReturn(message) }
        } else if let toasts {
            toasts.showSaveFailed { [weak self] in self?.change(saying: message, edit) }
        } else {
            errorMessage = Self.saveFailure
        }
    }

    /// A write from the field sheet (which stays open on failure) or the list's confirmed delete: a failure shows the
    /// notice both draw; a success says `message` once the sheet closes.
    private func persistForm(saying message: String) async -> Bool {
        let saved = await persist()
        if saved {
            toasts?.showOnReturn(message)
        } else {
            errorMessage = Self.saveFailure
        }
        return saved
    }

    /// Writes the working copy after every earlier write has finished, so the vault always ends with the newest state.
    /// A write that finds nothing new to say returns at once. On failure the working copy goes back to what the vault
    /// holds; the caller says it.
    private func persist() async -> Bool {
        let previous = lastWrite
        let write = Task { @MainActor [self] () -> Bool in
            _ = await previous?.value
            let snapshot = template
            guard snapshot != stored else { return true }
            do {
                try await profile.saveTemplate(snapshot)
                stored = snapshot
                return true
            } catch {
                let revert = Self.completed(profile: profile, catalog: catalog, now: now())
                template = revert
                stored = revert
                return false
            }
        }
        lastWrite = write
        isSaving = true
        let saved = await write.value
        if lastWrite == write {
            lastWrite = nil
            isSaving = false
        }
        return saved
    }

    // MARK: - Helpers

    static var saveFailure: String {
        String(interface: LocalizedStringResource(
            "recordTemplate.error.save",
            defaultValue: "We could not save this change. Check that your iPhone has space and try again."
        ))
    }

    /// The selected profession with the names of its catalog fields, which a field of hers may not repeat.
    private var selectedScope: RecordTemplateEditor.Scope? {
        selectedProfession.map { profession in
            RecordTemplateEditor.Scope(
                profession: profession, reservedNames: standardFields(for: profession).map { name(of: $0) }
            )
        }
    }

    private static func completed(profile: ProfileService, catalog: ProfessionCatalog, now: Date) -> RecordTemplate {
        RecordTemplateEditor.completed(
            profile.template, professions: profile.profile?.professions ?? [], catalog: catalog, now: now
        )
    }
}
