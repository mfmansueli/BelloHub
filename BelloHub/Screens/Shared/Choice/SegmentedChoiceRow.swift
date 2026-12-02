//
//  SegmentedChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// Two to four short peer options (D108 rule 3) as the native segmented control, which VoiceOver reads as one control
/// with its selected value, but only while every option's word fits whole in its segment at the width it has
/// (SEG-1, D113). The system segment cuts a word that does not fit ("Wochen…", "Seman…") and keeps 13 pt text at every
/// text size, so otherwise the same options take one row of equal cells (`SegmentGrid`, D136: always one row, as in
/// the prototype), whose words follow Dynamic Type up to the largest size at which every option fits whole on one line,
/// and hold it past that (the Large Content Viewer shows them large). Only more than four options give the inline menu
/// row (`MenuRow`). `SegmentedChoiceForm` owns the order of the forms and the sizes tried; the words are measured
/// (`SegmentFitLayout`, `SegmentGridLayout`), as `LabelValueLayout` measures a label and its value. Every segmented
/// choice in the app is this view (`check-ui-patterns.py` rule 6). `Value` may be optional, for a choice that starts
/// with none made: no segment is selected then, and the menu row reads `label(nil)` ("Choose").
///
/// Every form carries `identifier` on its control; the grid's container also carries
/// `<identifier>.grid.<columns>x<rows>` and the menu's `<identifier>.menu`, so a UI test knows which form it met.
struct SegmentedChoiceRow<Value: Hashable>: View {
    /// Where the choice's name shows.
    enum TitleStyle {
        /// A small label over the segments (a sheet's field): `metaStrong` in `ink2`, a heading for VoiceOver.
        case label
        /// The row's title over the segments in a card of settings: `bodyStrong` in `ink`.
        case rowTitle
        /// Nothing over the segments, because the screen already says what they switch (Day and Week); the menu row
        /// shows the name as its title, since its value alone would not say it.
        case menuOnly
        /// A section header right above names it, so neither form repeats it: the menu row shows only the value.
        case header
    }

    /// Where the choice sits, which decides the frame of the menu row when the segments give way to it.
    enum Placement {
        /// On the page or sheet background: the menu row gets its own card.
        case page
        /// A row of a `ListCard`: padded like the card's other rows, and the menu row is one of them.
        case listRow
        /// Inside something that already pads it (a card's content, the record's switch): the bare menu row.
        case inset
    }

    let title: LocalizedStringResource
    @Binding var selection: Value
    let options: [Value]
    let label: (Value) -> String
    /// On the control (the segmented picker or the menu row).
    let identifier: String
    var titleStyle = TitleStyle.label
    var placement = Placement.page

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.controlSize) private var controlSize
    @Environment(\.locale) private var locale

    private var forms: [SegmentedChoiceForm] {
        SegmentedChoiceForm.candidates(
            optionCount: options.count, accessibilitySize: dynamicTypeSize.isAccessibilitySize,
            gloveSize: controlSize >= .large
        )
    }

    var body: some View {
        let forms = forms
        let oneRow = forms.first { $0.gridTag != nil }
        // Explicit children, in `SegmentedChoiceForm`'s order: `ViewThatFits` tries each one as a candidate, and the
        // one row once per text size, largest first, each option on one line. None fitting, it shows the last: the
        // smallest size on up to two lines (`SegmentedChoiceForm.rowTries`).
        ViewThatFits(in: .horizontal) {
            if forms.contains(.segments) { segmented }
            if let oneRow {
                // One `ForEach` with one id per try: two children with one id stop the app inside `ViewThatFits`.
                ForEach(
                    SegmentedChoiceForm.rowTries(upTo: dynamicTypeSize, hasPhrases: hasPhrases), id: \.self
                ) { attempt in
                    grid(oneRow, textSize: attempt.textSize, wraps: attempt.wrapsBetweenWords)
                }
            }
            if forms.contains(.menu) { menu }
        }
    }

    /// Some option is several words, which the last resort may break onto two lines.
    private var hasPhrases: Bool { options.contains { label($0).contains(" ") } }

    // MARK: - Segments

    private var segmented: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            heading
            SegmentFitLayout {
                Picker(selection: $selection) { choices } label: { Text(title.localized(in: locale)) }
                    .pickerStyle(.segmented)
                    .frame(minHeight: Spacing.touchTarget)
                    .accessibilityIdentifier(identifier)
                ForEach(options, id: \.self) { option in
                    Text(verbatim: label(option)).font(Typography.systemSegmentLabel)
                        .hidden()
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(placement == .listRow ? Spacing.md : 0)
    }

    // MARK: - Grid

    /// The one row with its words at `textSize` at most (D136); the title over it keeps her own size.
    private func grid(_ form: SegmentedChoiceForm, textSize: DynamicTypeSize, wraps: Bool) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            heading
            SegmentGrid(
                accessibilityTitle: title.resolved(in: locale), selection: $selection, options: options, label: label,
                columns: form.gridColumns ?? 1, identifier: identifier, wrapsBetweenWords: wraps
            )
            .dynamicTypeSize(...textSize)
        }
        .padding(placement == .listRow ? Spacing.md : 0)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(identifier).\(form.gridTag ?? "grid")")
    }

    // MARK: - Title

    /// The choice's name over the segments or the grid, as `titleStyle` asks.
    @ViewBuilder
    private var heading: some View {
        switch titleStyle {
        case .label:
            // VoiceOver reads the segments one by one ("24 hr, 1 of 3"): the title before them says what for.
            titleText.font(Typography.metaStrong).foregroundStyle(Palette.ink2).accessibilityAddTraits(.isHeader)
        case .rowTitle:
            titleText.font(Typography.bodyStrong).foregroundStyle(Palette.ink)
        case .menuOnly, .header:
            EmptyView()
        }
    }

    /// The title over the segments wraps in the width the segments have; its length never decides whether they fit,
    /// so its ideal width is nothing.
    private var titleText: some View {
        Text(spoken: title, locale: locale)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Menu

    private var menu: some View {
        Group {
            switch placement {
            case .page: menuRow.padding(.horizontal, Spacing.md).belloCard(cornerRadius: Radius.tile)
            case .listRow: menuRow.padding(.horizontal, Spacing.md)
            case .inset: menuRow
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(identifier).menu")
    }

    private var menuRow: some View {
        MenuRow(
            title: title, selection: $selection, value: label(selection), showsTitle: titleStyle != .header,
            titleFont: titleStyle == .rowTitle ? Typography.bodyStrong : Typography.body,
            minHeight: placement == .inset ? Spacing.touchTarget : Spacing.gloveTarget
        ) {
            choices
        }
        .accessibilityIdentifier(identifier)
    }

    private var choices: some View {
        ForEach(options, id: \.self) { option in
            Text(verbatim: label(option)).tag(option)
        }
    }
}
