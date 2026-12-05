//
//  HomeView.swift
//  BelloHub
//

import SwiftUI

/// 2.1 Home, the first tab's root (D162): the greeting, the next visit with its round actions, the rest of today, the
/// list to sort out and the week. It reads the Services the screen needs from the environment and hands them to
/// `HomeContentView`, which owns the ViewModel (a View cannot read the environment in its `init`). The tab's stack adds
/// `.agendaDestinations()`.
struct HomeView: View {
    @Environment(AgendaDigestService.self) private var digest
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(ProfileService.self) private var profile
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FollowUpQueueService.self) private var queue
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(PermissionService.self) private var permissions: PermissionService?
    @Environment(NotificationService.self) private var notifications: NotificationService?
    @Environment(PublishingService.self) private var publishing: PublishingService?
    @Environment(MailboxService.self) private var mailbox: MailboxService?
    @Environment(FormResponseService.self) private var formResponses: FormResponseService?
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(ToastService.self) private var toasts: ToastService?
    /// Her notification switches, from the session's defaults (R2-02); missing only in previews.
    @Environment(NotificationSettingsService.self) private var notificationSettings: NotificationSettingsService?

    var body: some View {
        let settings = CalendarSettings(profile: profile.profile)
        HomeContentView(
            viewModel: HomeViewModel(
                settings: settings, digest: digest, bookingSetup: bookingSetup, queue: queue, inbox: inbox,
                permissions: permissions, notifications: notifications, publishing: publishing,
                mailbox: mailbox, formResponses: formResponses, registration: registration,
                subscription: subscription,
                prefs: notificationSettings?.prefsStore ?? InMemoryNotificationPrefsStore(),
                toasts: toasts, vault: vault
            ),
            settings: settings
        )
        // Her zone and week start are only known once her profile is read: new ones build a new ViewModel.
        .id(settings)
    }
}

#if DEBUG
#Preview {
    HomePreviewHost {
        NavigationStack { HomeView().agendaDestinations() }
    }
}
#endif
