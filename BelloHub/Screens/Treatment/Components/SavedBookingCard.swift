//
//  SavedBookingCard.swift
//  BelloHub
//

import SwiftUI

/// The visit's booking, still open after the record was saved (D163, S1): marked completed here, with one touch. What
/// went wrong is said on the card with Try again (D125); once it works the card goes.
struct SavedBookingCard: View {
    let viewModel: TreatmentFlowViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(spoken: title, locale: locale).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            Text("visitForm.saved.bookingOpen").font(Typography.meta).foregroundStyle(Palette.ink2)
            if viewModel.bookingCompletion == .failed {
                ErrorNotice(
                    message: LocalizedStringResource("appointment.error.action").resolved(in: locale),
                    actionTitle: "treatmentFlow.retry", action: { viewModel.completeBooking() }
                )
                .accessibilityIdentifier("treatmentFlow.saved.completeBookingError")
            }
            Button { viewModel.completeBooking() } label: { Text("appointment.action.complete") }
                .buttonStyle(.belloSecondary)
                .buttonLoading(viewModel.bookingCompletion == .working)
                .accessibilityIdentifier("treatmentFlow.saved.completeBooking")
        }
        .fixedSize(horizontal: false, vertical: true)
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
