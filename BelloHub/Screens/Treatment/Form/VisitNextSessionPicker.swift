//
//  VisitNextSessionPicker.swift
//  BelloHub
//

import SwiftUI

/// "Come back in": two, four, six or eight weeks (and the service's own interval) as chips, and "No return", with the
/// day it points to under them (the approved prototype; it was a menu row). Choosing one writes "4 wk" into the
/// record's next-session note; booking happens on the Saved step, and nothing is sent to the client from here. A note
/// in her own words (dictated) shows as it is, with no chip chosen.
struct VisitNextSessionPicker: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale

    private static let noReturn = "none"

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            VisitFieldLabel(name: LocalizedStringResource("treatmentFlow.next.interval").resolved(in: locale))
            TreatmentChipGroup(
                title: LocalizedStringResource("treatmentFlow.next.interval").resolved(in: locale),
                options: VisitReturnChoices.chips(serviceWeeks: viewModel.defaultWeeks).map(String.init)
                    + [Self.noReturn],
                isSelected: isSelected,
                label: label,
                identifier: { "treatmentFlow.next.weeks.\($0)" },
                onTap: tap,
                showsTitle: false
            )
            if let note = ownWords {
                Text(verbatim: note).font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("treatmentFlow.next.note")
            }
            if !viewModel.nextSessionNote.isEmpty {
                let day = viewModel.formatters.recentDate(
                    viewModel.suggestedDate(calendar: calendar), now: viewModel.now()
                )
                Text(spoken: LocalizedStringResource("visitForm.next.around", defaultValue: "Around \(day)"),
                     locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("treatmentFlow.next.date")
            }
        }
        .disabled(viewModel.isLocked)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("treatmentFlow.next.weeks")
    }

    /// A note she dictated or typed that is not one of the chips, shown as written.
    private var ownWords: String? {
        let note = viewModel.nextSessionNote
        return note.isEmpty || viewModel.chosenReturnWeeks != nil ? nil : note
    }

    private func isSelected(_ option: String) -> Bool {
        if option == Self.noReturn { return viewModel.nextSessionNote.isEmpty }
        return viewModel.chosenReturnWeeks.map(String.init) == option
    }

    private func label(_ option: String) -> String {
        guard let weeks = Int(option) else {
            return LocalizedStringResource("visitForm.next.none", defaultValue: "No return").resolved(in: locale)
        }
        return viewModel.formatters.weeksSpelled(weeks)
    }

    private func tap(_ option: String) {
        if let weeks = Int(option) {
            viewModel.setNextWeeks(weeks)
        } else {
            viewModel.set("", for: TreatmentFormField.nextSessionKey)
        }
    }
}
