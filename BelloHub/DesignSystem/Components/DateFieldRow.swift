//
//  DateFieldRow.swift
//  BelloHub
//

import SwiftUI

/// A day (or a day and time) picked with the native compact date picker: its name beside it while both fit on one
/// line, above it when they do not. The compact picker's button never wraps its date, so at the largest text sizes a
/// long date ("1 de dez. de 2026") was wider than the screen and pushed the whole sheet off its edges (W5 audit, AX5).
/// Stacked and still too wide, the date holds the largest size at which it fits, and the Large Content Viewer shows it
/// large, as `SegmentedChoiceRow` does with its words (D136). Every compact date field of a sheet is this view.
struct DateFieldRow<Title: View>: View {
    let title: Title
    @Binding var selection: Date
    var range: ClosedRange<Date>?
    var components: DatePickerComponents = .date
    /// On the picker, in whichever form shows.
    let identifier: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// One name in both arrangements: a `ViewThatFits` of the picker with its name inside and a stack of the two showed
    /// another copy of the name when the text grew, and the Dynamic Type audit read it as text that does not scale
    /// (HealthAudit 2026-12-03).
    var body: some View {
        LabelValueLayout(lineSpacing: Spacing.sm) {
            title.fixedSize(horizontal: false, vertical: true)
            // Explicit children in order: `ViewThatFits` shows the first that fits and, none fitting, the last.
            ViewThatFits(in: .horizontal) {
                // One `ForEach` with one id per try: two children with one id stop the app inside `ViewThatFits`.
                ForEach(dynamicTypeSize.stepsDown, id: \.self) { size in
                    picker
                        .labelsHidden()
                        .dynamicTypeSize(...size)
                        .frame(minHeight: Spacing.touchTarget)
                        .accessibilityIdentifier(identifier)
                }
            }
        }
    }

    /// The picker keeps the title as its own VoiceOver name, drawn or not.
    @ViewBuilder
    private var picker: some View {
        if let range {
            DatePicker(selection: $selection, in: range, displayedComponents: components) { title }
        } else {
            DatePicker(selection: $selection, displayedComponents: components) { title }
        }
    }
}

#Preview {
    @Previewable @State var day = Date()
    DateFieldRow(title: Text(verbatim: "Day"), selection: $day, identifier: "preview.date")
        .padding()
}
