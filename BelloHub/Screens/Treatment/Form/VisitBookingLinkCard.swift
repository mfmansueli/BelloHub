//
//  VisitBookingLinkCard.swift
//  BelloHub
//

import SwiftUI

/// Which booking this visit belongs to, when the form was opened without one (`TreatmentFlowViewModel+BookingLink`):
/// the booking it was linked to, with "Not this booking", or the question when several bookings of today fit.
struct VisitBookingLinkCard: View {
    @Bindable var viewModel: TreatmentFlowViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        if viewModel.bookingAutoLinked, let booking = viewModel.appointment {
            linked(booking)
        } else if !viewModel.bookingChoices.isEmpty, viewModel.canChangeBooking {
            question
        }
    }

    private func linked(_ booking: Appointment) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(spoken: LocalizedStringResource(
                "treatmentFlow.booking.linked", defaultValue: "Linked to the appointment at \(label(booking))."
            ), locale: locale)
                .font(Typography.body).foregroundStyle(Palette.ink)
            if viewModel.canChangeBooking {
                Button { viewModel.chooseBooking(nil) } label: { Text("treatmentFlow.booking.unlink") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("treatmentFlow.booking.unlink")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("treatmentFlow.booking.linked")
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("treatmentFlow.booking.question")
                .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                ForEach(viewModel.bookingChoices) { booking in
                    Button { viewModel.chooseBooking(booking) } label: { Text(spoken: label(booking), locale: locale) }
                        .buttonStyle(.belloChip(selected: false))
                        .accessibilityIdentifier("treatmentFlow.booking.choice.\(booking.id.uuidString)")
                }
                Button { viewModel.chooseBooking(nil) } label: { Text("treatmentFlow.booking.none") }
                    .buttonStyle(.belloChip(selected: false))
                    .accessibilityIdentifier("treatmentFlow.booking.none")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("treatmentFlow.booking.question")
    }

    /// "15:00 · Glow facial".
    private func label(_ booking: Appointment) -> String {
        "\(BidiIsolate.wrapLeftToRight(viewModel.formatters.time(booking.startsAt))) · "
            + BidiIsolate.wrap(booking.serviceName)
    }
}
