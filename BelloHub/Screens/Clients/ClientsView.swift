//
//  ClientsView.swift
//  BelloHub
//

import SwiftUI

/// 2.2 Clients. Everyone she serves, with search, the "have not been back" strip and, over the list, a count in the
/// word she chose for them beside the one filter. A native `List`, so it is lazy (2,000 clients stay smooth), refreshes
/// by pulling and gets swipe, search and Dynamic Type from the system. Loading, empty and error have their own states.
struct ClientsView: View {
    let onAdd: () -> Void
    let onImport: () -> Void
    /// The "not back" strip: the follow-up queue on "Not back" (CLI-07).
    let onOpenWinBack: () -> Void
    /// A row's swipe and long-press actions (CLI-24): a message to the client, a new appointment for the client.
    let onMessage: (UUID) -> Void
    let onBook: (UUID) -> Void

    @State private var viewModel: ClientsViewModel
    @Environment(ProfileService.self) private var profile
    /// Check-ins and health forms not looked at yet, for "To review" and the rows' badges; nil in previews.
    @Environment(MailboxService.self) private var mailbox: MailboxService?
    /// The answers to her forms she has not reviewed (FORMS-C); nil in previews.
    @Environment(FormResponseService.self) private var formResponses: FormResponseService?
    /// Her booking link for the empty list's "Share your booking link" (CLI-18); nil in previews.
    @Environment(BookingSetupService.self) private var bookingSetup: BookingSetupService?
    /// Nil in previews and tests without a registration gate: the counter never shows there.
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(\.locale) private var locale

    init(
        vault: VaultService, profile: ProfileService, onAdd: @escaping () -> Void, onImport: @escaping () -> Void,
        onOpenWinBack: @escaping () -> Void = {}, onMessage: @escaping (UUID) -> Void = { _ in },
        onBook: @escaping (UUID) -> Void = { _ in }
    ) {
        _viewModel = State(initialValue: ClientsViewModel(vault: vault, profile: profile))
        self.onAdd = onAdd
        self.onImport = onImport
        self.onOpenWinBack = onOpenWinBack
        self.onMessage = onMessage
        self.onBook = onBook
    }

    var body: some View {
        content
            // The brand's mist behind every state; before the sheets, which do not sit on it.
            .onClientMist(nil)
            .navigationTitle(Text(verbatim: profile.clientTerm.titlePlural(in: locale)))
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar { if showsToolbar { toolbar } }
            .task { viewModel.startListening() }
            .task {
                guard let bookingSetup, !bookingSetup.hasLoaded else { return }
                try? await bookingSetup.load(timeZoneID: profile.profile?.timeZoneID ?? TimeZone.current.identifier)
            }
            .onChange(of: profile.tags) { viewModel.tagsChanged() }
            .onChange(of: clientNews, initial: true) { viewModel.setNews(clientNews) }
            .onChange(of: navigation?.showsClientsToReview, initial: true) { showToReview() }
            .alert(Text("clientProfile.call.failedTitle"), isPresented: callFailed) {
                Button(role: .cancel) {} label: { Text("common.close") }
            } message: {
                Text("clientProfile.call.failedMessage")
            }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            ClientListSkeleton()
        } else if viewModel.errorMessage != nil && viewModel.list.entries.isEmpty {
            errorState
        } else if viewModel.isEmpty {
            emptyState
        } else {
            list
        }
    }

    /// Add is always one tap away once the list has loaded, empty or not; Import too (in the body while it is empty).
    private var showsToolbar: Bool {
        !viewModel.isLoading
    }

    /// The empty list is the screen: its block sits in the middle with the ways to start as one card of rows (canvas
    /// Cv-B "CL-02"): Import first, the quickest, then Add, both named after her word for them (owner, 2026-11-29),
    /// then her booking link. The toolbar keeps only the +.
    private var emptyState: some View {
        EmptyState(
            icon: .clients,
            // Spoken without the isolate marks around her word for clients ("No ⁨clients⁩ yet").
            title: Text(spoken: LocalizedStringResource(
                "clients.empty.title", defaultValue: "No \(termPlural) yet"
            ), locale: locale),
            message: Text("clients.empty.choose"),
            actions: emptyActions,
            footnote: Text("clients.empty.footnote")
        )
        .accessibilityIdentifier("clients.empty")
        .centeredOnScreen()
    }

    private var emptyActions: [EmptyStateAction] {
        var actions: [EmptyStateAction] = [
            .choice(
                importClientsTitle, subtitle: Text("clients.empty.import.subtitle"), icon: .download, area: .clients,
                badge: Text("clients.empty.import.badge"), id: "clients.empty.importButton", action: onImport
            ),
            .choice(
                addClientTitle, subtitle: Text("clients.empty.add.subtitle"), icon: .userPlus, area: .clients,
                id: "clients.empty.addButton", action: onAdd
            )
        ]
        // New clients also come from the link: sharing it is the other way to fill this list. With no link yet there
        // is nothing to share, so the row waits for one (as the button did, CLI-18).
        if let link = bookingSetup?.setup.slug.map({ BookingLink(slug: $0) }) {
            let sentence = ShareTexts(profile: profile.profile, link: link).shareMessage
            actions.append(.choice(
                Text("clients.empty.shareLink"), subtitle: Text("clients.empty.share.subtitle"), icon: .link,
                area: .agenda, id: "clients.empty.shareLinkButton",
                share: ClientLinkMessage(sentence: sentence, url: link.url).text
            ))
        }
        return actions
    }

    private var errorState: some View {
        EmptyState(
            icon: .alert, title: Text("clients.error.title"), message: Text(viewModel.errorMessage ?? ""),
            actions: [.primary(Text("clients.error.retry"), id: "clients.error.retryButton", action: viewModel.retry)]
        )
        .accessibilityIdentifier("clients.error")
        .centeredOnScreen()
    }

    // MARK: - List

    private var list: some View {
        withRotors(clientList)
    }

    private var clientList: some View {
        List {
            if showsTop { top }
            Section {
                if viewModel.hasNoMatches { noMatches }
                ForEach(viewModel.visible) { entry in row(for: entry) }
            } header: {
                countHeader
            } footer: {
                if viewModel.filter == .toReview {
                    Text("clients.toReview.footnote")
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("clients.toReview.footnote")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        // The list starts right under the title; its own margin left a gap where the search field was.
        .contentMargins(.top, Spacing.xs, for: .scrollContent)
        // A client who is added or deleted slides in or out (the list's own row animation, under our curve); search,
        // a filter, a load or an import change the list as a whole and never animate. At most a few rows at once, so
        // the 2,000-client list stays at full speed (docs/09-MOTION.md section 3.10).
        .motionRows(
            ids: viewModel.visible.map(\.id),
            context: [AnyHashable(viewModel.filter), AnyHashable(viewModel.searchText)]
        )
        .refreshable { await viewModel.refreshAsync() }
        .belloSearchField(text: searchText, prompt: Text(verbatim: searchPrompt))
        .accessibilityIdentifier("clients.list")
    }

    private func row(for entry: ClientListEntry) -> some View {
        NavigationLink(value: ClientsRoute.profile(clientID: entry.id)) {
            ClientRow(
                entry: entry, badge: .make(for: entry, tagsByID: viewModel.tagsByID), formatters: formatters,
                now: Date()
            )
        }
        .listRowBackground(Palette.surface)
        .listRowInsets(PersonRowMetrics.listInsets)
        // The jobs she opens a record for most, one swipe or a long press away (CLI-24). Archived clients keep only
        // the row: they are out of the daily lists on purpose.
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            if !entry.client.isArchived { rowActions(entry) }
        }
        .contextMenu {
            if !entry.client.isArchived { rowActions(entry) }
        }
        .accessibilityIdentifier("clients.row.\(entry.id.uuidString)")
    }

    private func rowActions(_ entry: ClientListEntry) -> ClientRowActions {
        ClientRowActions(
            clientID: entry.id, canCall: viewModel.canCall(entry), onBook: { onBook(entry.id) },
            onMessage: { onMessage(entry.id) }, onCall: { viewModel.call(entry) }
        )
    }

    /// How many, and the one filter (D167). It stays while nothing matches: the way back to everyone.
    private var countHeader: some View {
        SectionHeader(
            title: Text(verbatim: profile.clientTerm.countText(viewModel.count, in: locale)),
            trailing: .control(AnyView(ClientFilterMenu(
                filters: viewModel.filters,
                selection: Binding(get: { viewModel.filter }, set: { viewModel.select($0) }),
                tagsByID: viewModel.tagsByID, reviewCount: viewModel.reviewCount
            ))),
            placement: .inline, identifier: "clients.count"
        )
        .motionNumber(viewModel.count)
    }

    /// An empty result always has a way out: clear the search, back to everyone, or the archived clients it found.
    private var noMatches: some View {
        VStack(spacing: Spacing.sm) {
            Text(viewModel.isSearching ? "clients.noMatches.search" : "clients.noMatches.filter")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("clients.noMatches")
            if viewModel.archivedMatchCount > 0 {
                Button("clients.noMatches.showArchived", action: viewModel.showArchived)
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("clients.noMatches.showArchivedButton")
            }
            if viewModel.isSearching {
                Button("clients.noMatches.clearSearch", action: viewModel.clearSearch)
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("clients.noMatches.clearSearchButton")
            } else if viewModel.filter != .all {
                Button("clients.noMatches.showAll", action: viewModel.showAll)
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("clients.noMatches.showAllButton")
            }
        }
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget * 2)
        .padding(.vertical, Spacing.sm)
        .environment(\.isOnMist, false)
        .listRowBackground(Palette.surface)
    }

    // MARK: - Helpers

    private var callFailed: Binding<Bool> {
        Binding(get: { viewModel.callFailed }, set: { if !$0 { viewModel.dismissCallFailure() } })
    }

    private var searchText: Binding<String> {
        Binding(get: { viewModel.searchText }, set: { viewModel.setSearchText($0) })
    }

    private var termPlural: String {
        BidiIsolate.wrap(profile.clientTerm.pluralText(in: locale))
    }

    /// "Search clients", without isolate marks: the system field reads its prompt as its name, so a spoken label
    /// cannot reach it, and a one-line prompt that ends with the term needs no isolate to stay in order.
    private var searchPrompt: String {
        BidiIsolate.strip(
            LocalizedStringResource("clients.search.prompt", defaultValue: "Search \(termPlural)").resolved(in: locale)
        )
    }

    private var formatters: Formatters {
        let timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }
}

// MARK: - Above the list

private extension ClientsView {
    /// What sits over the list. No section at all while there is nothing: an empty one leaves a gap under the title.
    var showsTop: Bool {
        showsRefreshError || freeRegistrations != nil || viewModel.winBackCount > 0 || viewModel.doubled != nil
    }

    var showsRefreshError: Bool { viewModel.errorMessage != nil || viewModel.detailsFailed }

    /// The free registrations while their counter shows (FT-12): from the first one, never with a plan or before the
    /// plan is known.
    var freeRegistrations: RegistrationUsage? {
        guard let registration, let subscription,
              RegistrationNudge.showsClientsLine(registration.usage, planKnown: subscription.knowsPlan)
        else { return nil }
        return registration.usage
    }

    var top: some View {
        Section {
            Group {
                if showsRefreshError {
                    // Level 1 (D125): stale data is shown, nothing is blocked.
                    StatusLine(text: Text("clients.error.refresh"), icon: .alert, tone: .attention)
                        .padding(.horizontal, Spacing.gutter)
                }
                if let freeRegistrations { RegistrationCounterLine(usage: freeRegistrations) }
                if viewModel.winBackCount > 0 {
                    WinBackStrip(
                        counted: profile.clientTerm.countText(viewModel.winBackCount, in: locale), onOpen: onOpenWinBack
                    )
                }
                if let doubled = viewModel.doubled {
                    ClientDoubledLine(group: doubled, onKeep: viewModel.keepDoubledApart)
                }
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        }
    }
}

// MARK: - Rotors

private extension ClientsView {
    /// Client to client among those with an allergy noted, or who cancel often (`ClientsRotorEntries`). Offered
    /// from the whole list, so a search never re-creates the list; the stops follow the search and the filter.
    func withRotors(_ list: some View) -> some View {
        let visible = viewModel.visible
        let all = viewModel.list.entries
        return list
            .lazyRotor(
                "clientKnowledge.section.allergies", entries: ClientsRotorEntries.allergies(visible, locale: locale),
                label: \.label, isOffered: all.contains { !$0.client.allergies.isEmpty }, locale: locale
            )
            .lazyRotor(
                "clients.badge.cancelsOften", entries: ClientsRotorEntries.cancelsOften(visible, locale: locale),
                label: \.label, isOffered: all.contains(where: \.habits.cancelsOften), locale: locale
            )
    }
}

// MARK: - Toolbar and button titles

private extension ClientsView {
    /// Home's "Answers to see" asked for the list on To review.
    func showToReview() {
        guard navigation?.showsClientsToReview == true else { return }
        navigation?.showsClientsToReview = false
        viewModel.setSearchText("")
        viewModel.select(.toReview)
    }

    /// Who has something new she has not looked at, from the mailbox (D128) and her forms' answers (FORMS-C).
    var clientNews: [UUID: Set<ClientNewsItem.Kind>] {
        ClientNews.clientsWithNews(
            messages: mailbox?.messages ?? [], imports: mailbox?.imports ?? [],
            answers: [.formAnswer: Set((formResponses?.newResponses ?? []).map(\.clientID))]
        )
    }

    /// The + alone, as the approved prototype draws it (5C, 5J): Import is the first row of "Add client", a row of
    /// More, and the empty list's first choice.
    @ToolbarContentBuilder
    var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button(action: onAdd) {
                Label { addClientTitle } icon: { Image(icon: .plus) }
            }
            .accessibilityIdentifier("clients.addButton")
        }
    }

    var termSingular: String {
        BidiIsolate.wrap(profile.clientTerm.singularText(in: locale))
    }

    /// "Add client", "Add patient": the + and the empty list's Add row say what they add.
    var addClientTitle: Text {
        // The term is an argument, isolated by the system; the button's spoken label leaves the marks out.
        Text(spoken: LocalizedStringResource("clients.addClient", defaultValue: "Add \(termSingular)"), locale: locale)
    }

    var importClientsTitle: Text {
        Text(
            spoken: LocalizedStringResource("clients.importClients", defaultValue: "Import \(termPlural)"),
            locale: locale
        )
    }
}

#if DEBUG
#Preview {
    ClientsPreviewHost { world in
        NavigationStack {
            ClientsView(vault: world.vault, profile: world.profile, onAdd: {}, onImport: {})
        }
    }
}
#endif
