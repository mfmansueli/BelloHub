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

    @Environment(\.labeledValueRowsStack) private var cardStacks

    var body: some View {
        arranged
            .padding(.vertical, Spacing.sm)
            .padding(.horizontal, horizontalPadding)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .background { fitProbe }
            .accessibilityElement(children: combines ? .combine : .contain)
    }

    private var horizontalPadding: CGFloat { placement == .cardRow ? Spacing.md : 0 }

    /// Side by side while both fit whole (`LabelValueLayout`), unless a row of the same card had to stack: then every
    /// row of the card stacks, so one card never mixes the two (record › Remember at AX3, owner 2026-11-30, D139l).
    @ViewBuilder
    private var arranged: some View {
        if cardStacks {
            VStack(alignment: .leading, spacing: Spacing.xxs) { styledLabel; styledValue }
        } else {
            LabelValueLayout(spacing: Spacing.md) { styledLabel; styledValue }
        }
    }

    /// Tells the card whether this pair fits whole on one line, measured apart from how the row is drawn, so the
    /// card's decision never feeds back into it.
    private var fitProbe: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.md) { styledLabel; styledValue }
                .fixedSize()
                .preference(key: LabeledValueStacksKey.self, value: false)
            Color.clear.preference(key: LabeledValueStacksKey.self, value: true)
        }
        .padding(.horizontal, horizontalPadding)
        .hidden()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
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
    /// A value shown as written (a phone number, a name, a count already formatted).
    init(_ label: LocalizedStringKey, verbatim value: String, style: Style = .fact, placement: Placement = .cardRow) {
        self.init(label: Text(label), style: style, placement: placement) { Text(verbatim: value) }
    }
}

// MARK: - One arrangement per card

/// Whether any `LabeledValueRow` below cannot keep its pair on one line.
struct LabeledValueStacksKey: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) { value = value || nextValue() }
}

extension EnvironmentValues {
    /// Set by the card: every `LabeledValueRow` in it stacks.
    @Entry var labeledValueRowsStack = false
}

extension View {
    /// The rows inside decide their arrangement together: if one must stack, all stack (D139l). Every card
    /// (`belloCard`) applies it.
    func labeledValueRowsDecideTogether() -> some View {
        modifier(LabeledValueGroup())
    }
}

private struct LabeledValueGroup: ViewModifier {
    @State private var stacks = false

    func body(content: Content) -> some View {
        let binding = $stacks
        return content
            .environment(\.labeledValueRowsStack, stacks)
            .onPreferenceChange(LabeledValueStacksKey.self) { binding.wrappedValue = $0 }
            // A card's decision is its own: a card around it decides from its own rows.
            .transformPreference(LabeledValueStacksKey.self) { $0 = false }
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
