//
//  SavedBookingCard.swift
//  BelloHub
//

import SwiftUI

/// The visit's booking, still open after the record was saved (D163, S1; board 24): one line saying which booking and
/// that it still shows as booked, with a small Completed at its end (`RowWithEnd`, the shared row with one short
/// action, beside the words while they fit whole and under them otherwise). The button is the same small one, with the
/// same word, as Home's "To sort out" and the Alerts card (`VisitToCloseButtons`), so the action reads alike
/// everywhere. What went wrong is said on the card with
/// Try again (D125); once it works the card goes.
struct SavedBookingCard: View {
    let viewModel: TreatmentFlowViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            RowWithEnd(title: title) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(spoken: title, locale: locale).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text("visitForm.saved.bookingOpen").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            } end: {
                Button { viewModel.completeBooking() } label: { Text("toClose.action.complete") }
                    .buttonStyle(.belloCompactSecondary)
                    .buttonLoading(viewModel.bookingCompletion == .working)
                    // The short word on the button; VoiceOver hears the whole action.
                    .accessibilityLabel(Text("appointment.action.complete"))
                    .accessibilityInputLabels([Text("toClose.action.complete"), Text("appointment.action.complete")])
                    .accessibilityIdentifier("treatmentFlow.saved.completeBooking")
            }
            if viewModel.bookingCompletion == .failed {
                ErrorNotice(
                    message: LocalizedStringResource("appointment.error.action").resolved(in: locale),
                    actionTitle: "treatmentFlow.retry", action: { viewModel.completeBooking() }
                )
                .accessibilityIdentifier("treatmentFlow.saved.completeBookingError")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .environment(\.isOnMist, false)
    }

    /// "16:00 appointment": which booking; its service while the booking is not loaded.
    private var title: String {
        guard let booking = viewModel.appointment else { return viewModel.serviceName }
        let time = BidiIsolate.wrapLeftToRight(viewModel.formatters.time(booking.startsAt))
        return LocalizedStringResource("visitForm.next.markDone.detail", defaultValue: "\(time) appointment")
            .resolved(in: locale)
    }
}
