//
//  EditAppointmentView.swift
//  BelloHub
//

import SwiftUI

/// Edit appointment (D62-7, CV-NA8), as a sheet; Reschedule is this sheet with Date and time in focus (D338). It reads
/// the Services the screen needs from the environment and hands them to `EditAppointmentContent`, which owns the
/// ViewModel (a View cannot read the environment in its `init`).
struct EditAppointmentView: View {
    let appointmentID: UUID
    /// Opened as Reschedule: the form scrolls to Date and time.
    var focusesTime = false

    @Environment(AppointmentService.self) private var appointments
    @Environment(TimeBlockService.self) private var timeBlocks
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ClientLinkService.self) private var clientLinks
    @Environment(ToastService.self) private var toasts

    var body: some View {
        let settings = CalendarSettings(profile: profile.profile)
        let locale = profile.profile?.appLocaleID
        EditAppointmentContent(
            viewModel: EditAppointmentViewModel(
                appointmentID: appointmentID, appointments: appointments, vault: vault, clientLinks: clientLinks,
                toasts: toasts, timeZoneID: settings.timeZoneID, locale: locale,
                time: RescheduleViewModel(
                    appointmentID: appointmentID, timeZoneID: settings.timeZoneID, firstWeekday: settings.firstWeekday,
                    appointments: appointments, timeBlocks: timeBlocks, bookingSetup: bookingSetup, vault: vault,
                    clientLinks: clientLinks, locale: locale
                )
            ),
            settings: settings, focusesTime: focusesTime
        )
        // Her zone and week start are only known once her profile is read: new ones build a new ViewModel.
        .id(settings)
    }
}

#if DEBUG
#Preview {
    CalendarPreviewHost { world in
        EditAppointmentView(appointmentID: world.upcomingVisitID)
    }
}
#endif
