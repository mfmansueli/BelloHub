//
//  NewAppointmentView.swift
//  BelloHub
//

import SwiftUI

/// 3.1 New appointment, as a sheet. It reads the Services the screen needs from the environment and hands them to
/// `NewAppointmentContent`, which owns the ViewModel (a View cannot read the environment in its `init`, and
/// `AgendaSheet` builds this one with a plain `init`).
struct NewAppointmentView: View {
    let clientID: UUID?
    let startsAt: Date?
    var prefill = NewAppointmentPrefill()

    @Environment(AppointmentService.self) private var appointments
    @Environment(TimeBlockService.self) private var timeBlocks
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(MessageService.self) private var messages
    @Environment(ClientLinkService.self) private var clientLinks
    @Environment(ToastService.self) private var toasts
    @Environment(\.locale) private var locale

    var body: some View {
        let settings = CalendarSettings(profile: profile.profile)
        let fixedNow = LaunchOptions.current.uiNow
        NewAppointmentContent(
            viewModel: NewAppointmentViewModel(
                clientID: clientID, startsAt: startsAt, prefill: prefill, timeZoneID: settings.timeZoneID,
                firstWeekday: settings.firstWeekday, appointments: appointments, timeBlocks: timeBlocks,
                bookingSetup: bookingSetup, vault: vault, profileService: profile, messages: messages,
                clientLinks: clientLinks,
                localization: AppLocalization(locale: locale), toasts: toasts, now: { fixedNow ?? Date() }
            ),
            settings: settings
        )
        // Her zone and week start are only known once her profile is read: new ones build a new ViewModel.
        .id(settings)
    }
}

#if DEBUG
#Preview {
    CalendarPreviewHost { world in
        NewAppointmentView(clientID: world.clients.ana, startsAt: nil)
    }
}
#endif
