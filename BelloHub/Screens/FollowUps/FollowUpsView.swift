//
//  FollowUpsView.swift
//  BelloHub
//

import SwiftUI

/// 2.7 The follow-up queue (routine-a item 5), pushed from Home, Alerts, Week at a glance and Clients
/// (`AgendaRoute.followUps(filter)` and `.winBack`). It reads the Services from the environment and hands them to
/// `FollowUpsContentView`, which owns the ViewModel.
struct FollowUpsView: View {
    var filter: FollowUpFilter = .all

    @Environment(AgendaDigestService.self) private var digest
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(ProfileService.self) private var profile
    @Environment(FollowUpQueueService.self) private var queue
    @Environment(AppointmentService.self) private var appointments
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(ToastService.self) private var toasts: ToastService?
    /// Her notification switches, from the session's defaults (R2-02); missing only in previews.
    @Environment(NotificationSettingsService.self) private var notificationSettings: NotificationSettingsService?

    var body: some View {
        let settings = CalendarSettings(profile: profile.profile)
        FollowUpsContentView(
            viewModel: FollowUpsViewModel(
                settings: settings, digest: digest, bookingSetup: bookingSetup, queue: queue,
                appointments: appointments, inbox: inbox, filter: filter,
                prefs: notificationSettings?.prefsStore ?? InMemoryNotificationPrefsStore(), toasts: toasts
            )
        )
        // Her zone and week start are only known once her profile is read: new ones build a new ViewModel.
        .id(settings)
    }
}

#if DEBUG
#Preview {
    HomePreviewHost {
        NavigationStack { FollowUpsView() }
    }
}
#endif
