//
//  MainView.swift
//  BelloHub
//

import SwiftUI

/// System `TabView` with five tabs; every tab owns its `NavigationStack`. On iOS 26 the system tab bar is the floating
/// glass bar, so nothing is drawn by hand. The signed-in user's Services are created here as `@State` once they exist
/// (clients in S4, the calendar in S6) and injected with `.environment(...)`.
struct MainView: View {
    let onSignOut: () -> Void

    @Environment(ProfileService.self) private var profile
    @Environment(NotificationService.self) private var notifications
    @Environment(CalendarIntegrationService.self) private var calendar
    @Environment(NotificationSettingsService.self) private var notificationSettings
    @Environment(\.locale) private var locale
    @Environment(\.scenePhase) private var scenePhase
    @Environment(MainNavigation.self) private var navigation
    @Environment(AgendaDigestService.self) private var digest
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(MailboxService.self) private var mailbox: MailboxService?
    @Environment(FormResponseService.self) private var formResponses: FormResponseService?
    @Environment(FormLinkService.self) private var formLinks: FormLinkService?
    @Environment(AppLockService.self) private var lock
    @Environment(AvatarPhotoService.self) private var avatarPhotos: AvatarPhotoService?
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(FollowUpQueueService.self) private var followUps
    @Environment(SendQueueService.self) private var sendQueue
    @State private var taps = NotificationTapService.shared
    /// How many times Home was chosen again: its hero's sheen crosses once each time.
    @State private var homeVisits = 0

    var body: some View {
        @Bindable var navigation = navigation
        TabView(selection: $navigation.selection) {
            Tab(value: MainTab.home) {
                NavigationStack(path: $navigation.homePath) { HomeView().agendaDestinations() }
                    .environment(\.tabVisits, homeVisits)
            } label: {
                Label("main.tab.home", systemImage: Icon.home.symbolName)
            }
            .accessibilityIdentifier("main.tab.home")

            Tab(value: MainTab.clients) {
                ClientsTabView()
            } label: {
                Label {
                    Text(verbatim: profile.clientTerm.titlePlural(in: locale))
                } icon: {
                    Image(icon: .clients)
                }
            }
            .accessibilityIdentifier("main.tab.clients")

            Tab(value: MainTab.calendar) {
                NavigationStack(path: $navigation.calendarPath) { CalendarView().agendaDestinations() }
            } label: {
                Label("main.tab.calendar", systemImage: Icon.calendar.symbolName)
            }
            .accessibilityIdentifier("main.tab.calendar")

            Tab(value: MainTab.alerts) {
                NavigationStack(path: $navigation.alertsPath) { AlertsView().agendaDestinations() }
            } label: {
                Label("main.tab.alerts", systemImage: Icon.bell.symbolName)
            }
            .badge(alertsBadge)
            .accessibilityIdentifier("main.tab.alerts")

            Tab(value: MainTab.more) {
                MoreTab(onSignOut: onSignOut)
            } label: {
                Label("main.tab.more", systemImage: Icon.ellipsis.symbolName)
            }
            .accessibilityIdentifier("main.tab.more")
        }
        .onChange(of: navigation.selection) { _, tab in
            if tab == .home { homeVisits += 1 }
        }
        // The glass bar draws its own selection pill; only the selected item's foreground takes the selection ink.
        .tint(Palette.selectionInk)
        // The phone's pending notifications follow her calendar for as long as she is signed in and unlocked; her
        // "Bello Hub" calendar mirrors her visits the same way, when she switched Apple Calendar on (7.6). A lock stops
        // them (`RootView`) and this view stays under the Locked window (`LockCoverPresenter`), so they start again
        // on unlock, with the digest Home, Alerts and the badge read (its screens' own start ran only once).
        .task(id: lock.isLocked) {
            // The decrypted avatar photos leave memory while the app is locked (docs/06 section 4.4).
            guard !lock.isLocked else {
                avatarPhotos?.stopListening()
                return
            }
            wireSendQueueNotices()
            notifications.startListening()
            calendar.startListening()
            digest.startListening()
            avatarPhotos?.startListening()
        }
        // Signed out (or the app rebuilt for a new language): nothing of hers stays in memory.
        .onDisappear { avatarPhotos?.stopListening() }
        // A tapped notification opens its item; one tapped on a cold start or while locked waits for the unlock (T1).
        .task(id: TapTrigger(route: taps.pending, isLocked: lock.isLocked)) { await openTappedNotification() }
        // Event titles carry names only while the lock screen may show them.
        .onChange(of: notificationSettings.hideNamesOnLockScreen) { Task { await calendar.sync() } }
        // D176: the "messages to send" notices follow the queue: her decisions, her visits once read, her settings.
        .onChange(of: sendQueue.stored) { Task { await notifications.reschedule() } }
        .onChange(of: digest.isLoading) { Task { await notifications.reschedule() } }
        .onChange(of: notificationSettings.prefs) { Task { await notifications.reschedule() } }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await notifications.permissionMayHaveChanged() }
                // Calendar access may have changed in Settings while the app was away.
                Task { await calendar.sync() }
            }
        }
    }

    /// The notices of the send queue come from the same source as Alerts (D176), read when the plan is rebuilt.
    private func wireSendQueueNotices() {
        let source = SendQueueSource(
            digest: AgendaDigestSource(
                service: digest, bookingSetup: bookingSetup, settings: CalendarSettings(profile: profile.profile),
                prefs: notificationSettings.prefsStore
            ),
            followUps: followUps, queue: sendQueue, formLinks: formLinks
        )
        notifications.sendQueueNotices = { now in source.notices(now: now) }
        let queue = sendQueue
        notifications.messageDecisions = { queue.decisions }
    }

    /// What waits in Alerts from the booking site, from her clients' messages and from her own day (visits to close,
    /// records owed: JOURNEY-04); zero hides the badge.
    private var alertsBadge: Int {
        let now = Date()
        let settings = CalendarSettings(profile: profile.profile)
        let days = CalendarDays(timeZone: settings.timeZone, firstWeekday: settings.firstWeekday)
        let dayItems = AlertsBadge.dayItems(
            appointments: digest.appointments, marks: digest.recordMarks, clients: digest.clients, now: now,
            calendar: days.calendar
        )
        guard let inbox else { return dayItems }
        let mailboxItems = mailbox.map {
            AlertsBadge.mailboxItems(messages: $0.messages, undecryptable: $0.undecryptable)
        } ?? 0
        return AlertsBadge.count(
            snapshot: inbox.snapshot, refusedMoves: inbox.refusedMoves.count, conflicts: inbox.conflicts.count,
            mailboxItems: mailboxItems, dayItems: dayItems, now: now
        )
    }
}

// MARK: - Notification taps

extension MainView {
    /// What the tap task follows: a new route, or the lock lifting over one that waited.
    private struct TapTrigger: Equatable {
        let route: NotificationRoute?
        let isLocked: Bool
    }

    /// Opens the pending route. Her visits may still be loading on a cold start: it waits for them briefly, so a
    /// booking opens its visit instead of falling back to Alerts.
    private func openTappedNotification() async {
        guard taps.pending != nil, !lock.isLocked else { return }
        for _ in 0..<20 where digest.isLoading {
            try? await Task.sleep(for: .milliseconds(100))
        }
        guard let route = taps.take() else { return }
        navigation.open(NotificationDestination.resolve(route, lookup: notificationLookup))
    }

    private var notificationLookup: NotificationDestination.Lookup {
        let snapshot = inbox?.snapshot ?? InboxSnapshot()
        var appointments: [String: UUID] = [:]
        for visit in digest.appointments {
            if let bookingID = visit.bookingID { appointments[bookingID] = visit.id }
        }
        return NotificationDestination.Lookup(
            pendingRequestIDs: Set(snapshot.pendingRequests.map(\.id)),
            rescheduleRequestIDs: Dictionary(
                snapshot.pendingReschedules.map { ($0.bookingId, $0.id) }, uniquingKeysWith: { first, _ in first }
            ),
            appointmentIDs: appointments, filedItems: filedItems
        )
    }

    /// What arrived and was filed by itself, not seen yet: the answers to her forms and the health forms.
    private var filedItems: [String: NotificationDestination.Filed] {
        let answers = (formResponses?.newResponses ?? []).map {
            ($0.sourceItemID, NotificationDestination.Filed.answer(clientID: $0.clientID, responseID: $0.id))
        }
        let healthForms = (mailbox?.imports ?? []).map {
            ($0.id, NotificationDestination.Filed.healthForm(clientID: $0.clientID, formID: $0.formID))
        }
        return Dictionary(answers + healthForms) { first, _ in first }
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: nil)
    MainView(onSignOut: {})
        .environment(ProfileService(vault: vault))
        .environment(vault)
        .environment(ClientRegistrationService(vault: vault))
        .environment(AppLockService(keyManager: KeyManager()))
        .environment(BookingSetupService(vault: VaultService(repository: nil)))
        .environment(PublishingService.preview)
        .environment(AppointmentService(vault: VaultService(repository: nil)))
        .environment(TimeBlockService(vault: VaultService(repository: nil)))
        .environment(MessageService(vault: VaultService(repository: nil)))
        .environment(ClientLinkService(repository: OfflineInboxRepository()))
        .environment(AgendaDigestService(
            appointments: AppointmentService(vault: vault), timeBlocks: TimeBlockService(vault: vault), vault: vault
        ))
        .environment(NotificationService(
            appointments: AppointmentService(vault: vault), vault: vault, permissions: PermissionService(),
            profile: ProfileService(vault: vault)
        ))
        .environment(PermissionService())
        .environment(CalendarIntegrationService(provider: UITestCalendarAccess(), writer: UITestCalendarWriter()))
        .environment(NotificationSettingsService(permissions: PermissionService()))
        .environment(MainNavigation())
}
#endif
