//
//  ServicesViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Services screen (6.1) and its form (6.2): the list, add, edit, switch on or off, delete and
/// reorder. Every change is written to the vault first and shown after it confirms (CLAUDE.md section 2); a failed
/// write leaves the list as it was and says so, except a drag, which moves at once so the row does not snap back and
/// moves back if the write fails.
@MainActor
@Observable
final class ServicesViewModel {
    private(set) var services: [Service] = []
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    /// The list could not be read; the screen shows this with a retry.
    private(set) var errorMessage: String?
    /// A change could not be saved; the screen shows it above the list and the list stays as it was.
    private(set) var saveErrorMessage: String?
    /// What the contraindication picker offers, in her language. Empty until `loadContraindicationOptions()` ran.
    private(set) var contraindicationGroups: [ContraindicationGroup] = []
    /// How many visits still to come use each service, read with the list, so deleting one says it (SET-14).
    private(set) var upcomingVisits: [UUID: Int] = [:]
    /// How many people on her waitlist asked for each service, read with the list, so deleting one says it (SET-14).
    private(set) var waitingPeople: [UUID: Int] = [:]
    /// Her visits still to come could not be read, so `upcomingVisits` is not known (not zero): the delete dialog says
    /// it could not check instead of saying nothing (toasts.md 4.3, S59).
    private(set) var upcomingVisitsUnknown = false

    private let repository: (any ServicesRepository)?
    private let catalogProvider: any HealthFormCatalogProviding
    private let locale: Locale
    private let makeID: @Sendable () -> UUID
    private let now: @Sendable () -> Date
    /// Her waitlist as the server last sent it (`BookingSyncService.snapshot`); empty without a booking server.
    private let waitlist: @MainActor () -> [WaitlistRequest]
    /// What she just did, said once (toasts.md S58-S60); nil in previews and in tests that do not look.
    private let toasts: ToastService?

    init(
        repository: (any ServicesRepository)?,
        locale: Locale = .current,
        waitlist: @escaping @MainActor () -> [WaitlistRequest] = { [] },
        toasts: ToastService? = nil,
        catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        makeID: @escaping @Sendable () -> UUID = { UUID() },
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.repository = repository
        self.locale = locale
        self.catalogProvider = catalogProvider
        self.makeID = makeID
        self.now = now
        self.waitlist = waitlist
        self.toasts = toasts
    }

    /// The visits still to come that use `service`: they stay booked, with its name, if she deletes it.
    func upcomingVisitCount(for service: Service) -> Int {
        upcomingVisits[service.id] ?? 0
    }

    /// The people on her waitlist who asked for `service`: they stay on the list if she deletes it.
    func waitingCount(for service: Service) -> Int {
        waitingPeople[service.id] ?? 0
    }

    // MARK: - Reading

    /// Whether the list is empty and nothing is wrong: the screen shows its empty state with the next action.
    var showsEmptyState: Bool { hasLoaded && errorMessage == nil && services.isEmpty }

    /// Whether to draw placeholder rows: the first read is running and there is nothing to show yet.
    var showsSkeleton: Bool { isLoading && !hasLoaded && services.isEmpty }

    /// What the form needs to start a new service: the defaults, and the category most services use.
    func newDraft() -> ServiceDraft {
        var draft = ServiceDraft()
        draft.category = ServiceRules.suggestedCategory(among: services)
        return draft
    }

    func draft(for service: Service) -> ServiceDraft {
        ServiceDraft(service, locale: locale)
    }

    /// The categories the form offers as chips, with the one in the draft.
    func categories(including current: String) -> [String] {
        ServiceRules.categories(among: services, including: current)
    }

    func issues(in draft: ServiceDraft, editing id: UUID?) -> [ServiceFormIssue] {
        ServiceRules.issues(in: draft, among: services, editing: id, locale: locale)
    }

    // MARK: - Loading

    /// Entry point for appearing and retrying; `loadAsync()` is what `.refreshable` awaits.
    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }
        guard let repository else {
            errorMessage = Self.loadFailure
            return
        }
        do {
            services = ServiceRules.ordered(try await repository.services())
            // Best effort: without the count the delete dialog says it could not check, and what stays.
            let moment = now()
            let ahead = (try? await repository.loadAppointments(in: DateInterval(start: moment, end: .distantFuture)))
            upcomingVisitsUnknown = ahead == nil
            upcomingVisits = ServiceRules.upcomingVisits(in: ahead ?? [], now: moment)
            waitingPeople = ServiceRules.waitingPeople(in: waitlist())
        } catch {
            errorMessage = Self.loadFailure
        }
    }

    /// Reads the health-form catalog once, for the contraindication picker. A catalog that cannot be read leaves the
    /// picker with only "under 18"; the rest of the form still works.
    func loadContraindicationOptions() {
        guard contraindicationGroups.isEmpty else { return }
        let minorGroup = String(interface: LocalizedStringResource(
            "services.contra.group.client", defaultValue: "About the client"
        ))
        let minorTitle = String(interface: LocalizedStringResource("services.contra.minor", defaultValue: "Under 18"))
        let catalog = try? catalogProvider.catalog(for: AppLocalization(locale: locale))
        contraindicationGroups = catalog.map {
            ContraindicationOptions.groups(in: $0, minorGroupTitle: minorGroup, minorTitle: minorTitle)
        } ?? [ContraindicationGroup(
            id: ContraindicationOptions.aboutTheClientGroupID, title: minorGroup,
            options: [ContraindicationOption(
                token: ContraindicationMatcher.minorToken, title: minorTitle, summary: minorTitle
            )]
        )]
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    // MARK: - Editing

    /// Adds a service, or applies the draft to the one being edited. Returns whether it was saved; a draft with an
    /// issue returns false without touching anything (the form shows why while she types).
    @discardableResult
    func save(_ draft: ServiceDraft, editing service: Service?) async -> Bool {
        guard let repository else {
            // No vault (it is locked or unavailable): the form says it could not save instead of doing nothing.
            saveErrorMessage = Self.saveFailure
            return false
        }
        guard let built = ServiceRules.build(
            draft, among: services, editing: service, locale: locale, makeID: makeID
        ) else { return false }
        saveErrorMessage = nil
        do {
            try await repository.save(built)
            services = ServiceRules.ordered(services.filter { $0.id != built.id } + [built])
            toasts?.showOnReturn(ServicesToast.saved.message)
            return true
        } catch {
            saveErrorMessage = Self.saveFailure
            return false
        }
    }

    /// Deletes a service. Appointments that used it keep its name; nothing in a client's record changes. Returns
    /// whether it was deleted. She confirmed it first, so the toast has no Undo (toasts.md S59). `inEditor`: the
    /// form stays open on a failure and shows it there; from the list, the failure is a toast with Try again.
    @discardableResult
    func delete(_ service: Service, inEditor: Bool = false) async -> Bool {
        guard let repository else { return false }
        saveErrorMessage = nil
        let booked = upcomingVisitCount(for: service) > 0
        do {
            try await repository.deleteService(id: service.id)
            services.removeAll { $0.id == service.id }
            let words = booked ? ServicesToast.deletedVisitsStay.message : ServicesToast.deleted.message
            if inEditor { toasts?.showOnReturn(words) } else { toasts?.show(words) }
            return true
        } catch {
            if inEditor { saveErrorMessage = Self.saveFailure } else {
                report { [weak self] in _ = await self?.delete(service) }
            }
            return false
        }
    }

    /// Entry point for the swipe action; `setActiveAsync` is what tests await.
    func setActive(_ isActive: Bool, for service: Service) {
        Task { await setActiveAsync(isActive, for: service) }
    }

    func setActiveAsync(_ isActive: Bool, for service: Service) async {
        guard let repository, service.isActive != isActive else { return }
        // Not through the form's build: a switch changes one field and must never be refused over another one (an
        // old duplicate name) or re-read the price through text.
        let changed = ServiceRules.setting(service, active: isActive)
        saveErrorMessage = nil
        do {
            try await repository.save(changed)
            services = ServiceRules.ordered(services.filter { $0.id != changed.id } + [changed])
        } catch {
            report { [weak self] in await self?.setActiveAsync(isActive, for: service) }
        }
    }

    /// Entry point for the drag handles; `moveAsync` is what tests await.
    func move(from source: IndexSet, to destination: Int) {
        Task { await moveAsync(from: source, to: destination) }
    }

    func moveAsync(from source: IndexSet, to destination: Int) async {
        guard let repository else { return }
        let before = services
        let after = PositionRules.moving(before, from: source, to: destination)
        let changed = PositionRules.changed(from: before, to: after)
        guard !changed.isEmpty else { return }
        services = after
        saveErrorMessage = nil
        do {
            try await repository.save(changed)
        } catch {
            services = before
            report { [weak self] in await self?.moveAsync(from: source, to: destination) }
        }
    }

    // MARK: - Categories

    /// Her categories in the order they first appear (`ServiceRules.categories`): the rows of the Categories screen.
    var categories: [String] { ServiceRules.categories(among: services) }

    /// How many of her services are in `category`: a row of the Categories screen and "N services will have no
    /// category".
    func serviceCount(in category: String) -> Int {
        ServiceCategoryRules.count(of: category, among: services)
    }

    /// Renames `category` on every service in it, in one write (PICK-2). A name of another category (of `names`,
    /// her categories by default) joins the two under that one's spelling. Returns the name the category has now; nil
    /// when nothing changed (an empty or identical name, or a write that failed, which says so). A category only the
    /// service form knows yet has no service to rewrite, so it is renamed without a write.
    @discardableResult
    func renameCategory(_ category: String, to raw: String, among names: [String]? = nil) async -> String? {
        guard let name = ServiceCategoryRules.newName(renaming: category, to: raw, among: names ?? categories)
        else { return nil }
        let changed = ServiceCategoryRules.renaming(category, to: name, among: services)
        let written = await writeCategoryChange(changed) { [weak self] in
            _ = await self?.renameCategory(category, to: raw, among: names)
        }
        return written ? name : nil
    }

    /// Deletes `category`: its services stay, with no category, written together. Returns whether it was done. She
    /// confirmed it first, so the toast has no Undo.
    @discardableResult
    func deleteCategory(_ category: String) async -> Bool {
        let changed = ServiceCategoryRules.clearing(category, among: services)
        let written = await writeCategoryChange(changed) { [weak self] in _ = await self?.deleteCategory(category) }
        if written { toasts?.show(ServicesToast.categoryDeleted.message) }
        return written
    }

    /// Writes the services a category change touched, in one write, and shows them once the vault confirms. Nothing
    /// to write is a success.
    private func writeCategoryChange(
        _ changed: [Service], retry: @escaping @MainActor () async -> Void
    ) async -> Bool {
        guard !changed.isEmpty else { return true }
        guard let repository else {
            saveErrorMessage = Self.saveFailure
            return false
        }
        saveErrorMessage = nil
        do {
            try await repository.save(changed)
            let ids = Set(changed.map(\.id))
            services = ServiceRules.ordered(services.filter { !ids.contains($0.id) } + changed)
            return true
        } catch {
            report(retry: retry)
            return false
        }
    }

    /// A change from the list failed: a problem toast whose Try again repeats it (the notice above the list in
    /// previews and older tests, where there is no toast service).
    private func report(retry: @escaping @MainActor () async -> Void) {
        if let toasts { toasts.showSaveFailed(retry: retry) } else { saveErrorMessage = Self.saveFailure }
    }

    // MARK: - Messages

    private static var loadFailure: String {
        String(interface: LocalizedStringResource(
            "services.error.load",
            defaultValue: "We could not read your services. Check that your iPhone is unlocked and try again."
        ))
    }

    private static var saveFailure: String {
        String(interface: LocalizedStringResource(
            "services.error.save",
            defaultValue: "We could not save this change. Check that your iPhone has space and try again."
        ))
    }
}
