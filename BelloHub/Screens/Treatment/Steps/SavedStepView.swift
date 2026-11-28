//
//  SavedStepView.swift
//  BelloHub
//

import SwiftUI

/// The compact confirmation after "Finalize record": a small seal, the visit in one line, and three ways on. Open the
/// record, book the return, or finish. The 24-hour window is said in one sentence. Above the buttons, the next steps
/// after the visit (`SavedFollowUpCards`): the aftercare message, and after a reaction what she may do about it.
struct SavedStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onBook: (AgendaSheet) -> Void
    var onRecordSheet: (RecordSheet) -> Void = { _ in }
    let onDone: () -> Void

    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // The visit is saved: the one confirmation the clinical steps allow (docs/09-MOTION.md section 3.6).
                // It is small, takes no touch and never delays the buttons below.
                SuccessSeal(size: 56).announcesScreen("visitForm.saved.title")
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("visitForm.saved.title").font(Typography.title).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(spoken: viewModel.visitSubtitle, locale: locale)
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                    if let summary = summary {
                        Text(verbatim: summary).font(Typography.body).foregroundStyle(Palette.ink)
                            .lineLimit(3)
                            .accessibilityIdentifier("treatmentFlow.saved.summary")
                    }
                }
                Text("visitForm.saved.lock").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("treatmentFlow.saved.lock")
                if viewModel.offersToCompleteBooking { bookingCard }
                SavedFollowUpCards(viewModel: viewModel, onAgendaSheet: onBook, onRecordSheet: onRecordSheet)
                if viewModel.bookingCompletion == .done {
                    InlineNotice(style: .info, title: "visitForm.saved.bookingCompleted")
                        .accessibilityIdentifier("treatmentFlow.saved.bookingCompleted")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Palette.bg)
        .navigationBarBackButtonHidden()
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("treatmentFlow.saved")
        .safeAreaInset(edge: .bottom) {
            FlowBottomBar {
                Button(action: onDone) { Text("treatmentFlow.saved.done") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("treatmentFlow.saved.doneButton")
                Button { viewModel.path.append(.record) } label: { Text("visitForm.saved.open") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("treatmentFlow.saved.historyButton")
                Button {
                    onBook(.newAppointment(
                        clientID: viewModel.clientID, startsAt: viewModel.suggestedDate(calendar: calendar),
                        prefill: viewModel.returnVisitPrefill
                    ))
                } label: { Text("visitForm.saved.book") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("treatmentFlow.next.bookButton")
            }
        }
    }

    /// The booking is still "booked": an offer to close it too, never done by itself.
    private var bookingCard: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("visitForm.saved.bookingOpen").font(Typography.body).foregroundStyle(Palette.ink)
            if viewModel.bookingCompletion == .failed {
                Text("appointment.error.action").font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("treatmentFlow.saved.completeBookingError")
            }
            Button { viewModel.completeBooking() } label: { Text("appointment.action.complete") }
                .buttonStyle(.belloSecondary)
                .buttonLoading(viewModel.bookingCompletion == .working)
                .accessibilityIdentifier("treatmentFlow.saved.completeBooking")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
    }

    private var summary: String? {
        viewModel.savedRecord.flatMap { VisitSummaryText.make($0, list: viewModel.formatters.list) }
    }
}
