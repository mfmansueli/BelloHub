//
//  CancelAppointmentView.swift
//  BelloHub
//

import SwiftUI

/// 3.5 CancelAppointment, a sheet opened with `AgendaSheet.cancel`. It reads the Services from the environment and
/// hands them to `CancelAppointmentContentView`, which owns the ViewModel.
struct CancelAppointmentView: View {
    let appointmentID: UUID
    /// "Reschedule instead": hands over to the Reschedule sheet (one sheet at a time); nil hides the link.
    var onReschedule: (() -> Void)?
    @Environment(BookingSyncService.self) private var sync
    @Environment(AppointmentService.self) private var appointments
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(BookingSetupService.self) private var setup
    @Environment(MessageService.self) private var messages

    init(appointmentID: UUID, onReschedule: (() -> Void)? = nil) {
        self.appointmentID = appointmentID
        self.onReschedule = onReschedule
    }

    var body: some View {
        CancelAppointmentContentView(
            appointmentID: appointmentID, appointments: appointments, vault: vault, profile: profile, setup: setup,
            messages: messages, sync: sync, onReschedule: onReschedule
        )
    }
}

#if DEBUG
#Preview {
    AppointmentPreviewHost { world in
        CancelAppointmentView(appointmentID: world.upcoming)
    }
}
#endif
