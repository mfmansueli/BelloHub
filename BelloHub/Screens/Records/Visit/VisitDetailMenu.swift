//
//  VisitDetailMenu.swift
//  BelloHub
//

import SwiftUI

/// The menu of a visit's details: remember, report a reaction, correct a locked record, the visit day and its booking.
struct VisitDetailMenu: View {
    let viewModel: VisitDetailViewModel
    let formatters: Formatters
    let onRemember: () -> Void
    let onReportIncident: () -> Void
    let onSetDay: () -> Void

    @State private var isLinkingBooking = false

    var body: some View {
        Menu {
            if viewModel.state != .draft {
                Button(action: onRemember) {
                    Label { Text("rememberAlways.sheet.title") } icon: { Image(icon: .user) }
                }
                .accessibilityIdentifier("visitDetail.menu.remember")
                Divider()
            }
            Button(action: onReportIncident) {
                Label { Text("clientProfile.record.incident") } icon: { Image(icon: .alert) }
            }
            if viewModel.state == .locked {
                Button { viewModel.beginCorrection() } label: {
                    Label { Text("recordHistory.addCorrection") } icon: { Image(icon: .pencil) }
                }
            }
            Divider()
            Button(action: onSetDay) {
                Label { Text("visitDetail.setDay") } icon: { Image(icon: .calendar) }
            }
            if !viewModel.bookingCandidates.isEmpty {
                Button { isLinkingBooking = true } label: {
                    Label { Text("visitDetail.linkBooking") } icon: { Image(icon: .calendar) }
                }
                .accessibilityIdentifier("visitDetail.menu.linkBooking")
            }
        } label: {
            Image(icon: .ellipsis)
        }
        .accessibilityLabel(Text("clientRecord.menu.label"))
        // Voice Control: the name as VoiceOver says it, then the short word she is likely to say (P4).
        .accessibilityInputLabels([Text("clientRecord.menu.label"), Text("voiceControl.more")])
        .accessibilityIdentifier("visitDetail.menu")
        // On the menu, not its item: the item is gone once the menu closes, so the question opens from the button
        // she opened the menu with.
        .anchoredConfirmation(Text("visitDetail.linkBooking.title"), isPresented: $isLinkingBooking) {
            ForEach(viewModel.bookingCandidates) { booking in
                Button(label(booking)) { Task { await viewModel.linkBooking(booking) } }
                    .accessibilityIdentifier("visitDetail.linkBooking.\(booking.id.uuidString)")
            }
            Button(role: .cancel) {} label: { Text("common.cancel") }
        }
    }

    /// "15:00 · Glow facial", in the business time zone.
    private func label(_ booking: Appointment) -> String {
        let time = BidiIsolate.wrapLeftToRight(formatters.time(booking.startsAt))
        return "\(time) · \(BidiIsolate.wrap(booking.serviceName))"
    }
}
