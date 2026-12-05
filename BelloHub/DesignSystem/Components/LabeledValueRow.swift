//
//  LabeledValueRow.swift
//  BelloHub
//

import SwiftUI

/// One fact of a card: its label and its value ("Phone  +55 11 98765-4321", "Visits  9"), the one look every
/// label · value row of the app shares (D139a, the prototype's `.kv`): the label in `body` `ink2`, the value in
/// `body` `ink`, the same size and weight, so the color alone ranks them; at least 44 pt high, 16 pt in from the card's
/// edges and 8 pt above and below. Side by side only while both fit whole on one line, the value under the label
/// otherwise (`LabelValueLayout`, ROW-1): the record's Details showed the label smaller than the value and Habits the
/// value bolder (owner, 2026-11-30), so the pair lives here and a screen never builds it by hand
/// (`check-ui-patterns.py` rule 10).
///
/// `.setting` is the same row among a settings card's rows, read-only: the title in `bodyStrong` `ink` like `MenuRow`
/// and `ChoiceRow` beside it, and the value in `body` `ink` ("Back on  Not sure yet", "Duration  1 h"). One color rule
/// for every form (D139f): a value that opens a picker or a menu is the accent (`roseText`, those rows), a value that
/// only reads is `ink` (this row).
///
/// A value may set its own color (an unanswered health question in `ink2`, an allergy in the attention color); its
/// font stays the row's. One element for VoiceOver ("Visits, 9") unless the value keeps its own (selectable text).
struct LabeledValueRow<Value: View>: View {
    /// Where the row sits, which decides its horizontal padding only.
    enum Placement {
        /// A row of a `ListCard` (or any card that does not pad its rows): 16 pt in from the edges.
        case cardRow
        /// Inside something that already pads it (a card's content, a native list row): no horizontal padding.
        case inset
    }

    /// Which pair of looks: a fact of a card, or a read-only setting among setting rows.
    enum Style {
        /// Label `body` `ink2`, value `body` `ink` (the prototype's `.kv`).
        case fact
        /// Title `bodyStrong` `ink`, value `body` `ink`: read-only beside `MenuRow` / `ChoiceRow`, whose values open.
        case setting
    }

    let label: Text
    var style = Style.fact
    var placement = Placement.cardRow
    /// Off for a row whose value is a control of its own (a Fill link): the label and the control stay two elements.
    var combines = true
    @ViewBuilder var value: Value

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        arranged
            .padding(.vertical, Spacing.sm)
            .padding(.horizontal, horizontalPadding)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .accessibilityElement(children: combines ? .combine : .contain)
    }

    private var horizontalPadding: CGFloat { placement == .cardRow ? Spacing.md : 0 }

    /// Side by side while both fit whole (`LabelValueLayout`), except at the accessibility sizes: there every row
    /// stacks, so one card never mixes the two ("Allergies  Add" beside its stacked neighbours in record › Remember at
    /// AX3, owner 2026-11-30, D139l). Deciding by the size, not by each pair, needs no measuring of the card's rows.
    private var arranged: some View {
        LabelValueLayout(spacing: Spacing.md, alwaysStacks: dynamicTypeSize.isAccessibilitySize) {
            styledLabel
            styledValue
        }
    }

    private var styledLabel: some View {
        label
            .font(style == .fact ? Typography.body : Typography.bodyStrong)
            .foregroundStyle(style == .fact ? Palette.ink2 : Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var styledValue: some View {
        value
            .font(Typography.body)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - A label from the catalog

extension LabeledValueRow {
    init(
        _ label: LocalizedStringKey, style: Style = .fact, placement: Placement = .cardRow,
        @ViewBuilder value: () -> Value
    ) {
        self.init(label: Text(label), style: style, placement: placement, value: value)
    }
}

extension LabeledValueRow where Value == Text {
    /// A value shown as written (a phone number, a name, a count already formatted). It is read without the bidi
    /// isolates that keep it in order on screen (an Arabic price: "1,234.50 R$" with the symbol isolated), which
    /// VoiceOver and a braille line would carry as characters.
    init(_ label: LocalizedStringKey, verbatim value: String, style: Style = .fact, placement: Placement = .cardRow) {
        // The Design System depends only on itself, so not `BidiIsolate.strip`: the same four marks.
        let spoken = value.filter { !"\u{2066}\u{2067}\u{2068}\u{2069}".contains($0) }
        self.init(label: Text(label), style: style, placement: placement) {
            Text(verbatim: value).accessibilityLabel(Text(verbatim: spoken))
        }
    }
}

#if DEBUG
#Preview {
    ListCard(dividerInset: Spacing.md) {
        LabeledValueRow("clientRecord.info.phone", verbatim: "+55 11 98765-4321")
        LabeledValueRow("clientRecord.info.email", verbatim: "marina.costa@exemplo.com")
        LabeledValueRow("clientProfile.habits.visits", verbatim: "9")
    }
    .padding()
    .background(Palette.bg)
}
#endif
