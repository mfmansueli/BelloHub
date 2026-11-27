//
//  EditAppointmentView.swift
//  BelloHub
//

import SwiftUI

/// Edit appointment (D62-7), as a sheet. It reads the Services the screen needs from the environment and hands them
/// to `EditAppointmentContent`, which owns the ViewModel (a View cannot read the environment in its `init`).
struct EditAppointmentView: View {
    let appointmentID: UUID
    /// "Change time": the caller opens Reschedule in place of this sheet.
    let onChangeTime: () -> Void

    @Environment(AppointmentService.self) private var appointments
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ClientLinkService.self) private var clientLinks
    @Environment(ToastService.self) private var toasts

    var body: some View {
        let settings = CalendarSettings(profile: profile.profile)
        EditAppointmentContent(
            viewModel: EditAppointmentViewModel(
                appointmentID: appointmentID, appointments: appointments, vault: vault, clientLinks: clientLinks,
                toasts: toasts, timeZoneID: settings.timeZoneID, locale: profile.profile?.appLocaleID
            ),
            settings: settings, onChangeTime: onChangeTime
        )
        .id(settings)
    }
}

#if DEBUG
#Preview {
    CalendarPreviewHost { world in
        EditAppointmentView(appointmentID: world.upcomingVisitID) {}
    }
}
#endif
