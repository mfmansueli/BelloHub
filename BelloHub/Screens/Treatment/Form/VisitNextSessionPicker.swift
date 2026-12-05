//
//  VisitNextSessionPicker.swift
//  BelloHub
//

import SwiftUI

/// "Come back in" on the visit's line (D163, R3): one to eight weeks (and the service's own interval), a day she
/// picks, no return, or her own words, as a list with a check, with the day it points to under it. Weeks write "4 wk"
/// into the record's next-session note and a day writes that day; booking happens on the Saved step, and nothing is
/// sent to the client from here. Words of hers (dictated, typed) show as they are, with no row chosen.
struct VisitNextSessionPicker: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onWrite: () -> Void

    @State private var picksDay = false
    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale

    private static let noReturn = "none"
    private static let day = "day"

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            OptionCheckList(
                title: Text("treatmentFlow.next.interval"),
                options: VisitReturnChoices.weeks(serviceWeeks: viewModel.defaultWeeks).map(String.init)
                    + [Self.day, Self.noReturn],
                isSelected: isSelected,
                label: label,
                identifier: { "treatmentFlow.next.weeks.\($0)" },
                onTap: tap,
                showsTitle: false, isCard: false
            )
            if picksDay { dayPicker }
            WriteMoreBox(text: ownWords ?? "", identifier: "treatmentFlow.next.note", action: onWrite)
            if viewModel.chosenReturnWeeks != nil {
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

    /// A day she picked, or words she dictated or typed, shown as written.
    private var ownWords: String? {
        let note = viewModel.nextSessionNote
        return note.isEmpty || viewModel.chosenReturnWeeks != nil ? nil : note
    }

    /// The day goes into the note as a date she reads; it is not one of the weeks the reminders count from.
    private var dayPicker: some View {
        DatePicker(
            selection: Binding(
                get: { viewModel.extras.returnDay ?? viewModel.suggestedDate(calendar: calendar) },
                set: { viewModel.setNextDay($0) }
            ),
            in: viewModel.now()..., displayedComponents: .date
        ) { Text("visitForm.next.day") }
        .datePickerStyle(.compact)
        .frame(minHeight: Spacing.gloveTarget)
        .accessibilityIdentifier("treatmentFlow.next.day")
    }

    private func isSelected(_ option: String) -> Bool {
        if option == Self.noReturn { return viewModel.extras.saidNoReturn }
        if option == Self.day { return viewModel.extras.returnDay != nil }
        return viewModel.chosenReturnWeeks.map(String.init) == option
    }

    private func label(_ option: String) -> String {
        if option == Self.day { return LocalizedStringResource("visitForm.next.day").resolved(in: locale) }
        guard let weeks = Int(option) else {
            return LocalizedStringResource("visitForm.next.none", defaultValue: "No return visit").resolved(in: locale)
        }
        return viewModel.formatters.weeksSpelled(weeks)
    }

    private func tap(_ option: String) {
        if let weeks = Int(option) {
            picksDay = false
            viewModel.setNextWeeks(weeks)
        } else if option == Self.day {
            picksDay.toggle()
            if picksDay, viewModel.extras.returnDay == nil {
                viewModel.setNextDay(viewModel.suggestedDate(calendar: calendar))
            }
        } else {
            picksDay = false
            viewModel.sayNoReturn()
        }
    }
}
