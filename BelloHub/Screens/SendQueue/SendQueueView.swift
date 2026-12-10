//
//  SendQueueView.swift
//  BelloHub
//

import SwiftUI

/// "See all" of the send queue (D176), pushed from Alerts: it reads the Services from the environment and hands them
/// to `SendQueueContentView`, which owns the ViewModel.
struct SendQueueView: View {
    @Environment(AgendaDigestService.self) private var digest
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(ProfileService.self) private var profile
    @Environment(FollowUpQueueService.self) private var followUps
    @Environment(SendQueueService.self) private var queue
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(NotificationSettingsService.self) private var notificationSettings: NotificationSettingsService?
    @Environment(FormLinkService.self) private var formLinks: FormLinkService?

    var body: some View {
        let settings = CalendarSettings(profile: profile.profile)
        SendQueueContentView(viewModel: SendQueueViewModel(
            settings: settings, digest: digest, bookingSetup: bookingSetup, followUps: followUps, queue: queue,
            prefs: notificationSettings?.prefsStore ?? InMemoryNotificationPrefsStore(),
            regionChannel: AgendaBusinessContext(profile: profile.profile).preferredChannel, toasts: toasts,
            formLinks: formLinks
        ))
        .id(settings)
    }
}
