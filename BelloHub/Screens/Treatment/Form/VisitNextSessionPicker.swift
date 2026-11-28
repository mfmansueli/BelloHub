//
//  VisitNextSessionPicker.swift
//  BelloHub
//

import SwiftUI

/// When she would like the client back: the week intervals (the service's own among them) in the native menu row
/// (D108: a short fixed set), and the date it points to. Choosing one writes "4 wk" into the record's next-session
/// note; booking happens in the confirmation, and nothing is sent to the client from here. A note in her own words
/// (dictated) shows as it is, with no interval ticked.
struct VisitNextSessionPicker: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale

    private var shownValue: String {
        let note = viewModel.nextSessionNote
        return note.isEmpty ? noneText : note
    }

    private var noneText: String {
        LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            MenuRow(
                title: "treatmentFlow.next.interval",
                selection: Binding(
                    get: { viewModel.chosenReturnWeeks },
                    set: { weeks in
                        if let weeks {
                            viewModel.setNextWeeks(weeks)
                        } else if viewModel.chosenReturnWeeks != nil {
                            viewModel.set("", for: TreatmentFormField.nextSessionKey)
                        }
                    }
                ),
                value: shownValue, minHeight: Spacing.gloveTarget
            ) {
                // "None" clears a chosen interval; a note in her own words is not ticked, so it is never cleared here.
                Text(verbatim: noneText).tag(Int?.none)
                ForEach(viewModel.weekChoices, id: \.self) { weeks in
                    Text(verbatim: viewModel.formatters.weeks(weeks)).tag(Int?.some(weeks))
                }
            }
            .padding(.horizontal, Spacing.md)
            .belloCard(cornerRadius: Radius.tile)
            .disabled(viewModel.isLocked)
            .accessibilityIdentifier("treatmentFlow.next.weeks")
            if !viewModel.nextSessionNote.isEmpty {
                Text(verbatim: viewModel.formatters.weekdayDayMonth(viewModel.suggestedDate(calendar: calendar)))
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .accessibilityIdentifier("treatmentFlow.next.date")
            }
        }
    }
}
