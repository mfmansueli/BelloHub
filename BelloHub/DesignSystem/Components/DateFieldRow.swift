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

    /// The text sizes the stacked form tries, largest first: hers, then smaller steps down to one that always fits.
    private var stackedSizes: [DynamicTypeSize] {
        [dynamicTypeSize] + [.accessibility3, .accessibility1, .xxxLarge, .large].filter { $0 < dynamicTypeSize }
    }

    var body: some View {
        // Explicit children in order: `ViewThatFits` shows the first that fits and, none fitting, the last.
        ViewThatFits(in: .horizontal) {
            picker
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityIdentifier(identifier)
            // One `ForEach` with one id per try: two children with one id stop the app inside `ViewThatFits`.
            ForEach(stackedSizes, id: \.self) { size in
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    // The picker keeps the title as its VoiceOver label, so the visible one is not read twice.
                    title.accessibilityHidden(true)
                    picker
                        .labelsHidden()
                        .dynamicTypeSize(...size)
                        .frame(minHeight: Spacing.touchTarget)
                        .accessibilityIdentifier(identifier)
                }
            }
        }
    }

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
