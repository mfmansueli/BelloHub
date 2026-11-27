//
//  WaitlistView.swift
//  BelloHub
//

import SwiftUI

/// 2.9 Waitlist, pushed with `AgendaRoute.waitlist` (from Alerts). It reads the Services from the environment and
/// hands them to `WaitlistContentView`, which owns the ViewModel.
struct WaitlistView: View {
    /// A time she just freed (Cancel's done screen, WORK-09); nil shows the next time the server knows is free.
    var freed: WaitlistBoard.OpenTime?
    @Environment(BookingSyncService.self) private var sync
    @Environment(ProfileService.self) private var profile
    @Environment(VaultService.self) private var vault
    @Environment(MessageService.self) private var messages
    @Environment(BookingSetupService.self) private var setup
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        let settings = CalendarSettings(profile: profile.profile)
        WaitlistContentView(
            viewModel: WaitlistViewModel(
                sync: sync, timeZone: settings.timeZone, vault: vault, messages: messages,
                link: setup.setup.slug.map { BookingLink(slug: $0) },
                business: AgendaBusinessContext(profile: profile.profile), freed: freed, toasts: toasts
            ),
            settings: settings
        )
        // Her zone and week start are only known once her profile is read: new ones build a new ViewModel.
        .id(settings)
    }
}
