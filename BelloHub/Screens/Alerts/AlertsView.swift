//
//  AlertsView.swift
//  BelloHub
//

import SwiftUI

/// 2.4 Alerts, the fourth tab's root: booking and reschedule requests and the waitlist from the server (S8), then what
/// the phone knows by itself: the visit that starts soon and one row for everyone to reach out to (the follow-up
/// queue, routine-a item 5). It reads the Services from the environment and
/// hands them to `AlertsContentView`, which owns the ViewModel. The tab's stack adds `.agendaDestinations()`.
struct AlertsView: View {
    @Environment(AgendaDigestService.self) private var digest
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(ProfileService.self) private var profile
    @Environment(PermissionService.self) private var permissions
    @Environment(NotificationService.self) private var notifications
    @Environment(BookingSyncService.self) private var inbox
    @Environment(MailboxService.self) private var mailbox
    @Environment(FollowUpQueueService.self) private var queue
    @Environment(SendQueueService.self) private var sendQueue: SendQueueService?
    @Environment(VaultService.self) private var vault
    @Environment(\.photoProcessing) private var photos
    @Environment(ToastService.self) private var toasts: ToastService?
    /// Her notification switches, from the session's defaults (R2-02); missing only in previews.
    @Environment(NotificationSettingsService.self) private var notificationSettings: NotificationSettingsService?
    @Environment(FormLinkService.self) private var formLinks: FormLinkService?
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(FormsService.self) private var forms: FormsService?

    var body: some View {
        let settings = CalendarSettings(profile: profile.profile)
        AlertsContentView(
            viewModel: AlertsViewModel(
                settings: settings, digest: digest, bookingSetup: bookingSetup, permissions: permissions,
                notifications: notifications,
                prefs: notificationSettings?.prefsStore ?? InMemoryNotificationPrefsStore(),
                inbox: inbox, mailbox: mailbox, queue: queue, sendQueue: sendQueue,
                regionChannel: AgendaBusinessContext(profile: profile.profile).preferredChannel,
                vault: vault, photos: photos, toasts: toasts, formLinks: formLinks, responses: responses,
                forms: forms
            )
        )
        // Her zone and week start are only known once her profile is read: new ones build a new ViewModel.
        .id(settings)
    }
}

#if DEBUG
#Preview {
    HomePreviewHost {
        NavigationStack { AlertsView().agendaDestinations() }
    }
}
#endif
