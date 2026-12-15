//
//  ClientsViewModel.swift
//  BelloHub
//

import Foundation
import Observation
import os

/// State and actions of the Clients list: it watches the vault, builds the entries once per change
/// (`ClientListBuilder`, off the main actor) and narrows them by the filter and the search (`ClientListFilter`,
/// `ClientSearch`). Views read `visible`; nothing recomputes while she scrolls or types in an unrelated field.
@MainActor
@Observable
final class ClientsViewModel {
    private(set) var list = ClientList.empty
    /// The entries the screen shows: `list` narrowed by `filter` and `searchText`, in reading order.
    private(set) var visible: [ClientListEntry] = []
    private(set) var isLoading = true
    private(set) var errorMessage: String?
    private(set) var filter = ClientListFilter.all
    private(set) var searchText = ""
    /// Archived clients the search would find; a search on another filter never shows them, so the empty result says
    /// how many there are and offers the Archived filter.
    private(set) var archivedMatchCount = 0
    /// A row's Call could not place the call (no SIM, the simulator): the screen says so.
    private(set) var callFailed = false
    /// The services, record marks or plans behind the row badges could not be read: the list keeps what it had and
    /// says so (toasts.md 4.3, C03), instead of quietly missing a "Due to return".
    private(set) var detailsFailed = false

    private let vault: VaultService
    private let profile: ProfileService
    private let phone: any PhoneLaunching
    private let now: @Sendable () -> Date
    /// Internal for +Doubled.
    private(set) var clients: [Client] = []
    private var appointments: [Appointment] = []
    private var services: [Service] = []
    /// Every record's clear mark: walk-ins count as visits, and a chosen "Come back in" sets the return.
    private var marks: [RecordMark] = []
    /// Her treatment plans, so a plan's session due puts the client under "Due to return" (FT-02).
    private var plans: [SessionPlan] = []
    /// What arrived per client and she has not looked at, from the mailbox (D128); the view hands it in.
    private var newsByClient: [UUID: Set<ClientNewsItem.Kind>] = [:]
    private var hasClients = false
    private var hasAppointments = false
    private let listeners = TaskBag()
    /// Counts the builds started, so a slow one that finishes late never overwrites a newer one.
    private var buildGeneration = 0

    /// D208: the doubled clients she chose to keep apart (`DuplicateGroup.key`), so the line comes once per copy.
    /// Internal for +Doubled.
    let keptDuplicates: KeptDuplicates
    var keptDuplicateKeys: Set<String>

    init(
        vault: VaultService, profile: ProfileService, phone: any PhoneLaunching = PhoneLauncher(),
        keptDuplicates: KeptDuplicates = KeptDuplicates(), now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.vault = vault
        self.profile = profile
        self.phone = phone
        self.keptDuplicates = keptDuplicates
        keptDuplicateKeys = keptDuplicates.keys
        self.now = now
    }

    // MARK: - Derived

    /// The filters, in the order they are shown.
    var filters: [ClientListFilter] {
        ClientListFilter.filters(tags: profile.tags, hasArchived: list.hasArchived, hasNews: reviewCount > 0)
    }

    /// How many clients have something new ("To see 2").
    var reviewCount: Int {
        list.entries.filter { !$0.client.isArchived && !(newsByClient[$0.id] ?? []).isEmpty }.count
    }

    /// The mailbox changed: the rows' badges and "To see" follow it.
    func setNews(_ news: [UUID: Set<ClientNewsItem.Kind>]) {
        guard news != newsByClient else { return }
        newsByClient = news
        if !filters.contains(filter) { filter = .all }
        applyQuery()
    }

    /// The tags by id, for the row badges.
    var tagsByID: [UUID: Tag] {
        Dictionary(profile.tags.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    /// How many people the screen shows under the filter ("12 clients").
    var count: Int { visible.count }

    /// Nobody is registered at all (archived clients count): the screen invites her to add the first one.
    var isEmpty: Bool { list.entries.isEmpty }

    /// Someone is registered, but the filter and the search leave no one.
    var hasNoMatches: Bool { !list.entries.isEmpty && visible.isEmpty }

    var isSearching: Bool { !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// The "haven't been back" strip over the whole list and the filter of those due to return (CV-CL1, FD-39), not
    /// under another filter or a search, which are about someone else.
    var winBackCount: Int {
        ClientsWinBackStrip.count(filter: filter, isSearching: isSearching, candidates: list.winBack.count)
    }

    // MARK: - Query

    func select(_ filter: ClientListFilter) {
        guard filter != self.filter else { return }
        self.filter = filter
        applyQuery()
    }

    func setSearchText(_ text: String) {
        guard text != searchText else { return }
        searchText = text
        applyQuery()
    }

    /// "Clear search" on an empty result.
    func clearSearch() {
        setSearchText("")
    }

    /// "Show all" on a filter that leaves no one, or "Look in Archived" when only archived clients match the search.
    func showAll() { select(.all) }

    func showArchived() { select(.archived) }

    /// Her tags changed under the filter (a tag was deleted or renamed): fall back to everyone if the filter is
    /// gone, and narrow again.
    func tagsChanged() {
        if !filters.contains(filter) { filter = .all }
        applyQuery()
    }

    // MARK: - Row actions

    /// The row offers Call only when the number can be dialed.
    func canCall(_ entry: ClientListEntry) -> Bool {
        entry.client.phoneE164.flatMap(PhoneLauncher.telURL(forE164:)) != nil
    }

    /// Fire-and-forget entry point for a row's Call (CLI-24).
    func call(_ entry: ClientListEntry) {
        Task { await callAsync(entry) }
    }

    func callAsync(_ entry: ClientListEntry) async {
        guard let number = entry.client.phoneE164 else { return }
        callFailed = !(await phone.call(number))
    }

    func dismissCallFailure() {
        callFailed = false
    }

    // MARK: - Listening

    /// Starts watching the vault. Safe to call again: a running watch is kept.
    func startListening() {
        guard listeners.isEmpty else { return }
        guard let repository = vault.repository else { return fail() }
        listeners.add([
            Task { [weak self] in
                await self?.refreshAsync()
                for await clients in repository.clients() {
                    guard let self, !Task.isCancelled else { return }
                    self.clients = clients
                    self.hasClients = true
                    await self.rebuild(reloadingServices: true)
                }
            },
            Task { [weak self] in
                for await appointments in repository.appointments(in: Self.everything) {
                    guard let self, !Task.isCancelled else { return }
                    self.appointments = appointments
                    self.hasAppointments = true
                    await self.rebuild(reloadingServices: false)
                }
            }
        ])
    }

    /// Stops watching and forgets what was loaded, so a sign-out leaves nothing behind.
    func stopListening() {
        listeners.cancelAll()
        clients = []
        appointments = []
        services = []
        marks = []
        hasClients = false
        hasAppointments = false
        buildGeneration += 1
        list = .empty
        visible = []
        isLoading = true
        errorMessage = nil
        detailsFailed = false
        filter = .all
        searchText = ""
        archivedMatchCount = 0
    }

    // MARK: - Refresh

    /// "Try again" on the error screen (CLI-16): stops the watch and starts it again from nothing, so a first start
    /// that failed (a read error the watch swallowed, a stream that ended) never leaves a list that stays empty.
    func retry() {
        listeners.cancelAll()
        isLoading = true
        errorMessage = nil
        startListening()
    }

    /// Reads the vault again and says so when it cannot: the watch swallows read errors (a locked vault would look like
    /// an empty list), so this is where "could not load" comes from. For `.refreshable` and the first load.
    func refreshAsync() async {
        guard let repository = vault.repository else { return fail() }
        do {
            clients = try await repository.allClients()
            appointments = try await repository.loadAppointments(in: Self.everything)
            services = try await repository.services()
            marks = try await repository.recordMarks()
            // Plans only add "Due to return" for a session: a failure keeps the list and says so.
            if let loaded = try? await repository.allSessionPlans() {
                plans = loaded
                detailsFailed = false
            } else {
                detailsFailed = true
            }
            hasClients = true
            hasAppointments = true
            await rebuild(reloadingServices: false)
        } catch {
            fail()
        }
    }

    // MARK: - Private

    private static let everything = DateInterval(start: .distantPast, end: .distantFuture)

    private func fail() {
        isLoading = false
        errorMessage = String(interface: LocalizedStringResource("clients.error.message"))
    }

    private func rebuild(reloadingServices: Bool) async {
        if reloadingServices, let repository = vault.repository {
            var failed = false
            do { services = try await repository.services() } catch { failed = true }
            // The clients stream fires on every vault change: a record just written is read here.
            do { marks = try await repository.recordMarks() } catch { failed = true }
            do { plans = try await repository.allSessionPlans() } catch { failed = true }
            detailsFailed = failed
        }
        // Wait for both first answers: a list built from clients alone would flash "New" on every client.
        guard hasClients, hasAppointments else { return }
        buildGeneration += 1
        let generation = buildGeneration
        let (currentClients, currentAppointments, currentServices, currentMarks, currentPlans) =
            (clients, appointments, services, marks, plans)
        let (moment, businessCalendar) = (now(), calendar)
        let built = await Task.detached(priority: .userInitiated) {
            ClientListBuilder.build(
                clients: currentClients, appointments: currentAppointments, services: currentServices,
                marks: currentMarks, plans: currentPlans, now: moment, calendar: businessCalendar
            )
        }.value
        guard generation == buildGeneration else { return }
        list = built
        isLoading = false
        errorMessage = nil
        if !filters.contains(filter) { filter = .all }
        applyQuery()
    }

    private var withNews: [ClientListEntry] {
        guard !newsByClient.isEmpty else { return list.entries }
        return list.entries.map { entry in
            var entry = entry
            entry.news = newsByClient[entry.id] ?? []
            return entry
        }
    }

    private func applyQuery() {
        visible = PerformanceSignposts.signposter.withIntervalSignpost(PerformanceSignposts.clientSearch) {
            ClientSearch.filter(filter.apply(to: withNews), query: searchText, tags: profile.tags)
        }
        archivedMatchCount = ClientSearch.archivedMatches(
            list.entries, filter: filter, query: searchText, tags: profile.tags
        ).count
    }

    /// The business time zone decides what "a month ago" and "this afternoon" mean (docs/07 section 2.4).
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return calendar
    }
}
