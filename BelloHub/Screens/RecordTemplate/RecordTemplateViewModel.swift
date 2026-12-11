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

    /// Her sealed word lists (the client's allergies…, the reaction, the aftercare): the suggestions of the app's own
    /// things (D292). Nil in older tests and previews: those rows then show no words.
    let options: OptionCatalogService?
    /// Her products, the suggestions of the products field (MR-S1). Nil without a vault.
    let products: ProductsViewModel?
    /// Where "Used on N records" is counted (her clients and their records), read once when a sheet asks.
    let usageSource: (any ClientRepository & TreatmentRepository)?
    var usageData: (records: [TreatmentRecord], clients: [Client])?

    private var chosenProfession: ProfessionID?
    private var lastWrite: Task<Bool, Never>?
    /// The last template the vault is known to hold, so a write that has nothing new to say is skipped.
    private var stored: RecordTemplate

    private let profile: ProfileService
    private let serviceSource: (any AgendaRepository)?
    /// What she just did, said once (docs/plans/toasts.md S50-S54); nil in previews and in tests that do not look.
    let toasts: ToastService?
    private let now: @Sendable () -> Date
    private let makeID: @Sendable () -> UUID

    init(
        profile: ProfileService,
        catalog: ProfessionCatalog,
        services: (any AgendaRepository)? = nil,
        toasts: ToastService? = nil,
        options: OptionCatalogService? = nil,
        products: (any CatalogRepository)? = nil,
        usage: (any ClientRepository & TreatmentRepository)? = nil,
        now: @escaping @Sendable () -> Date = { Date() },
        makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.profile = profile
        self.serviceSource = services
        self.options = options
        self.products = products.map { ProductsViewModel(repository: $0, toasts: toasts) }
        self.usageSource = usage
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

    /// Fields switched on and in total for a profession, for "7 of 8 on".
    func counts(for profession: ProfessionID) -> (on: Int, total: Int) {
        template.fieldCounts(for: [profession])
    }

    /// Whether she can still add a field of her own to the profession, at visits or on the client's record.
    func canAddField(for profession: ProfessionID, place: RecordFieldPlace = .visit) -> Bool {
        RecordTemplateEditor.ownFields(in: template, for: profession, place: place).count
            < RecordTemplateEditor.maximumCustomFields
    }

    /// The first thing wrong with a draft for the selected profession (nil when it can be saved), for the sheet to show
    /// while she types.
    func issue(
        in draft: RecordFieldDraft, editing key: String? = nil, place: RecordFieldPlace = .visit
    ) -> RecordFieldIssue? {
        guard var scope = selectedScope else { return .notFound }
        scope.place = place
        return RecordTemplateEditor.issue(in: draft, template: template, scope: scope, editing: key)
    }

    /// The field as the template holds it now (after a save from another screen), nil once it is deleted.
    func current(_ key: String) -> RecordFieldSetting? {
        template.fields.first { $0.profession == selectedProfession && $0.key == key }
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
            await options?.loadIfNeeded()
            await products?.loadAsync()
            await loadServices()
            let fresh = Self.completed(profile: profile, catalog: catalog, now: now())
            template = fresh
            stored = fresh
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "recordTemplate.error.load",
                defaultValue: "Couldn't open your fields. Unlock your iPhone and try again."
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
                    We could not read your services, so fields can't be limited to some of them for now.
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
    /// The row moves to the other list, so the toast says what happened (board 8I).
    func setField(_ key: String, on: Bool) {
        guard let profession = selectedProfession else { return }
        change(saying: (on ? RecordTemplateToast.fieldOn : .fieldOff).message) { [now] in
            RecordTemplateEditor.setting(key, on: on, for: profession, in: $0, now: now())
        }
    }

    /// One of the app's own things of the visit switched off or on again (D336): the visit form follows at once; what
    /// records hold stays.
    func setThing(_ thing: BuiltInThing, on: Bool) {
        guard thing.canSwitchOff else { return }
        change(saying: (on ? RecordTemplateToast.fieldOn : .fieldOff).message) { [now] in
            RecordTemplateEditor.settingThing(thing.rawValue, on: on, in: $0, now: now())
        }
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

    /// "Adicionar" or "Salvar" in the field editor: a new field of `place`, or every change to `field` at once
    /// (D130). Returns the field as the vault now holds it, or nil when nothing was saved (like `addField`).
    func saveField(
        _ draft: RecordFieldDraft, editing field: RecordFieldSetting?, place: RecordFieldPlace
    ) async -> RecordFieldSetting? {
        guard let field else { return await createField(draft, place: place) }
        return await updateField(field.key, with: draft) ? current(field.key) : nil
    }

    /// Adds a field of hers to the selected profession. Returns whether it was saved: false when the draft is not
    /// valid (the sheet shows why) or the vault refused the write (the sheet, which stays open, shows the error).
    func addField(_ draft: RecordFieldDraft, place: RecordFieldPlace = .visit) async -> Bool {
        await createField(draft, place: place) != nil
    }

    /// `addField`, with the field it made: the door the new-field sheet was opened from fills it or shows it.
    func createField(_ draft: RecordFieldDraft, place: RecordFieldPlace) async -> RecordFieldSetting? {
        guard var scope = selectedScope else { return nil }
        scope.place = place
        let known = Set(template.fields.map(\.id))
        let result = RecordTemplateEditor.adding(draft, to: template, scope: scope, makeID: makeID, now: now())
        guard case .success(let updated) = result,
              let created = updated.fields.first(where: { !known.contains($0.id) }) else { return nil }
        errorMessage = nil
        template = updated
        return await persistForm(saying: RecordTemplateToast.fieldAdded.message) ? created : nil
    }

    /// Renames one of her fields or changes its options or unit. Same result as `addField`.
    func updateField(_ key: String, with draft: RecordFieldDraft) async -> Bool {
        guard let scope = selectedScope else { return false }
        let tags = current(key).map { catalogTags(of: $0) } ?? []
        let result = RecordTemplateEditor.updating(
            key, with: draft, in: template, scope: scope, now: now(), catalogTags: tags
        )
        guard case .success(let updated) = result else { return false }
        let wasOn = current(key)?.isOn
        errorMessage = nil
        template = updated
        return await persistForm(saying: RecordTemplateToast.saved(wasOn: wasOn, isOn: current(key)?.isOn).message)
    }

    /// Deletes one of her fields. What saved treatment records hold for it is not touched. Confirmed first, so the
    /// toast has no Undo (S53, S54); from the field sheet it lands on the list once the sheet has closed.
    func deleteField(_ key: String) async -> Bool {
        guard let profession = selectedProfession else { return false }
        errorMessage = nil
        template = RecordTemplateEditor.removing(key, for: profession, from: template, now: now())
        return await persistForm(saying: RecordTemplateToast.fieldDeleted.message, failure: Self.saveFailure)
    }

    /// Entry point for the drag handles over one list the screen shows (the fields in use, or her client fields).
    func moveFields(_ list: [RecordFieldSetting], from source: IndexSet, to destination: Int) {
        let ids = list.map(\.id)
        change { [now] in
            RecordTemplateEditor.movingFields(ids, from: source, to: destination, in: $0, now: now())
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
    private func persistForm(
        saying message: String, failure: String = RecordTemplateViewModel.fieldSaveFailure
    ) async -> Bool {
        let saved = await persist()
        if saved {
            toasts?.showOnReturn(message)
        } else {
            errorMessage = failure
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

    /// Makes one of the app's lists hers, or gives it back to the profession (`RecordTemplate.ownedLists`), saved like
    /// a switch. Returns whether the vault has it.
    func setOwned(_ list: OptionContext, _ isOwned: Bool) async -> Bool {
        guard template.owns(list) != isOwned else { return true }
        errorMessage = nil
        var updated = template
        if isOwned { updated.ownedLists.append(list) } else { updated.ownedLists.removeAll { $0 == list } }
        updated.updatedAt = now()
        template = updated
        return await persist()
    }

    // MARK: - Helpers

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
