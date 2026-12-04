//
//  SendOneByOneView.swift
//  BelloHub
//

import SwiftUI

/// "Send one by one" (D176), the sheet over Alerts and "See all": it reads the services from the environment and
/// hands them to `SendOneByOneContentView`, which owns the ViewModel.
struct SendOneByOneView: View {
    let run: SendQueueRun

    @Environment(SendQueueService.self) private var queue
    @Environment(MessageService.self) private var messages
    @Environment(BookingSetupService.self) private var setup
    @Environment(ProfileService.self) private var profile
    @Environment(AppointmentService.self) private var appointments
    @Environment(AgendaDigestService.self) private var digest
    @Environment(ClientLinkService.self) private var links: ClientLinkService?
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        SendOneByOneContentView(viewModel: SendOneByOneViewModel(
            items: run.items, queue: queue, messages: messages, setup: setup, profile: profile,
            appointments: appointments, digest: digest, links: links, toasts: toasts
        ))
    }
}

extension View {
    /// Presents "Send one by one" for a run of messages.
    func sendOneByOne(item: Binding<SendQueueRun?>) -> some View {
        belloSheet(item: item) { run in SendOneByOneView(run: run).toastHost(inPresentation: true) }
    }
}
