//
//  MessageClientView.swift
//  BelloHub
//

import SwiftUI

/// 3.6 MessageClient, a sheet opened with `AgendaSheet.message`. It reads the Services from the environment and hands
/// them to `MessageClientContentView`, which owns the ViewModel.
struct MessageClientView: View {
    let appointmentID: UUID
    let suggested: BuiltInQuickReply?
    @Environment(AppointmentService.self) private var appointments
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(BookingSetupService.self) private var setup
    @Environment(MessageService.self) private var messages
    @Environment(ClientLinkService.self) private var links
    @Environment(ToastService.self) private var toasts

    init(appointmentID: UUID, suggested: BuiltInQuickReply? = nil) {
        self.appointmentID = appointmentID
        self.suggested = suggested
    }

    var body: some View {
        MessageClientContentView(
            appointmentID: appointmentID, suggested: suggested, appointments: appointments, vault: vault,
            profile: profile, setup: setup, messages: messages, links: links, toasts: toasts
        )
    }
}

#if DEBUG
#Preview {
    AppointmentPreviewHost { world in
        MessageClientView(appointmentID: world.upcoming)
    }
}
#endif
