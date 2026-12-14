//
//  PriceCard.swift
//  BelloHub
//

import SwiftUI

/// The one price card (canvas E1-E7, P1, D260), first under the name in the service editor and in the package editor:
/// the value first, in the order she thinks ("how much is it?"), then how it shows on her page (a native menu), then a
/// live line that says what a client sees and changes as she types or picks, so she sees the result instead of reading
/// a rule (design language, "For someone new to apps"). The value that is not a number says so inside the card (E13).
/// With options the value is the lowest option's and only reads here (E7). The words of the line and the label come
/// from `PriceCardRules`.
///
/// Identifiers (`idPrefix` first): `.priceField`, `.priceValue` (with options), `.priceModeMenu`, `.priceLine`,
/// `.priceError`, `.valueMissing` (the chip).
struct PriceCard: View {
    /// Where the value comes from.
    enum Amount {
        /// Typed in the card.
        case typed(Binding<String>)
        /// The lowest option's (E7), nil while no option has one.
        case fromOptions(Decimal?)
    }

    let amount: Amount
    @Binding var display: PriceDisplay
    /// The ways the page can show it (four for a service and a package, D260).
    var offered: [PriceDisplay] = PriceDisplay.allCases
    /// Nothing saved yet: no amber before she has started (E1).
    let isNew: Bool
    let formatters: Formatters
    /// The value's label while it is shown on the page ("Price", "Package price").
    var label: LocalizedStringKey = "services.priceCard.price"
    /// What the line says before the price ("6 sessions" for a package, P1).
    var linePrefix: String?
    /// Opened from a "No price yet" row: the field takes the focus and the number pad (E3).
    var focusesOnAppear = false
    let idPrefix: String

    @FocusState private var isFocused: Bool
    @Environment(\.locale) private var locale

    private var hasOptions: Bool {
        if case .fromOptions = amount { return true }
        return false
    }

    private var value: Decimal? {
        switch amount {
        case .typed(let text): PriceInput(text.wrappedValue, locale: locale).amount
        case .fromOptions(let lowest): lowest
        }
    }

    private var isInvalid: Bool {
        guard case .typed(let text) = amount else { return false }
        return PriceInput(text.wrappedValue, locale: locale).isInvalid
    }

    private var showsChip: Bool {
        PriceCardRules.showsMissingChip(amount: value, display: display, hasOptions: hasOptions, isNew: isNew)
    }

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            valueRow
                .fieldError(isInvalid ? "services.editor.priceInvalid" : nil, identifier: "\(idPrefix).priceError")
            modeRow
            LiveResultLine(text: Text(verbatim: lineWords), identifier: "\(idPrefix).priceLine")
        }
    }

    // MARK: - Rows

    @ViewBuilder
    private var valueRow: some View {
        switch amount {
        case .typed(let text):
            LabeledValueRow(label: fieldTitle, style: .setting, combines: false) {
                HStack(spacing: Spacing.sm) {
                    if showsChip { StatusChip.valueMissing.accessibilityIdentifier("\(idPrefix).valueMissing") }
                    PriceField(
                        text: text, label: fieldLabel, prompt: Text.prompt(verbatim: formatters.moneyTotal(0)),
                        isInvalid: isInvalid
                    )
                    .focused($isFocused)
                    .accessibilityIdentifier("\(idPrefix).priceField")
                }
            }
            .frame(minHeight: 56)
            .onAppear { if focusesOnAppear { isFocused = true } }
        case .fromOptions(let lowest):
            LabeledValueRow(label: Text(label), style: .setting) {
                VStack(alignment: .trailing, spacing: Spacing.xxs) {
                    if showsChip {
                        StatusChip.valueMissing.accessibilityIdentifier("\(idPrefix).valueMissing")
                    } else if let lowest {
                        Text(verbatim: formatters.money(lowest))
                    }
                    Text("services.priceCard.lowestOption").font(Typography.footnote).foregroundStyle(Palette.ink2)
                }
            }
            .frame(minHeight: 56)
            .accessibilityIdentifier("\(idPrefix).priceValue")
        }
    }

    private var modeRow: some View {
        MenuRow(
            title: "services.priceCard.onPage",
            selection: Binding(
                get: { PriceCardRules.shownMode(display, hasOptions: hasOptions) }, set: { display = $0 }
            ),
            value: PriceCardRules.shownMode(display, hasOptions: hasOptions).label.resolved(in: locale),
            wrapsInPicker: false
        ) {
            // A toggle's two sibling texts are the system menu item's title and the short line under it, with the
            // check on the chosen one (services E2, FD-58); a picker's option showed only its first line.
            ForEach(PriceCardRules.modes(offered, hasOptions: hasOptions), id: \.self) { mode in
                Toggle(isOn: Binding(
                    get: { PriceCardRules.shownMode(display, hasOptions: hasOptions) == mode },
                    set: { if $0 { display = mode } }
                )) {
                    Text(mode.label.resolved(in: locale))
                    Text(verbatim: modeHint(mode))
                }
                .accessibilityIdentifier("\(idPrefix).priceModeMenu.\(mode.rawValue)")
            }
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityIdentifier("\(idPrefix).priceModeMenu")
    }

    // MARK: - Words

    /// "Price" while the page shows it; "Price, just for you (optional)" when it never leaves her iPhone (E5, E6).
    private var fieldLabel: LocalizedStringKey {
        PriceCardRules.isJustForYou(display) ? "services.priceCard.priceJustForYou" : label
    }

    /// The row's title, spoken without the " · " of "Price · just for you (optional)" (W8 audit).
    private var fieldTitle: Text {
        guard PriceCardRules.isJustForYou(display) else { return Text(label) }
        return Text(spoken: LocalizedStringResource("services.priceCard.priceJustForYou"), locale: locale)
    }

    private var lineWords: String {
        switch PriceCardRules.line(amount: value, display: display, hasOptions: hasOptions, isNew: isNew) {
        case .appearsWhenTyped:
            return LocalizedStringResource("services.priceCard.appearsWhenTyped").resolved(in: locale)
        case .offUntilValue:
            return LocalizedStringResource("services.priceCard.offUntilValue").resolved(in: locale)
        case .sees(.hidden) where linePrefix == nil:
            // A sentence of its own: "No price" alone is the amber chip's word for a value that is missing.
            return LocalizedStringResource("services.priceCard.noPrice").resolved(in: locale)
        case .sees(let label):
            let words = [linePrefix, priceWords(label)].compactMap { $0 }.joined(separator: " · ")
            return LocalizedStringResource("services.priceCard.sees", defaultValue: "Clients see: \(words)")
                .resolved(in: locale)
        }
    }

    /// The short line under each choice of the menu: what the client will read, with her own value once typed.
    private func modeHint(_ mode: PriceDisplay) -> String {
        let money = value.map { formatters.money($0) }
        switch mode {
        case .show:
            guard let money else {
                return LocalizedStringResource("services.priceCard.mode.show.hintPlain").resolved(in: locale)
            }
            return LocalizedStringResource(
                "services.priceCard.mode.show.hint", defaultValue: "The exact price, like \(money)"
            ).resolved(in: locale)
        case .startingFrom:
            guard let money else {
                return LocalizedStringResource("services.priceCard.mode.startingFrom.hintPlain").resolved(in: locale)
            }
            let words = LocalizedStringResource("services.price.from", defaultValue: "From \(money)")
                .resolved(in: locale)
            return LocalizedStringResource("services.priceCard.mode.startingFrom.hint", defaultValue: "“\(words)”")
                .resolved(in: locale)
        case .onRequest:
            return LocalizedStringResource("services.priceCard.mode.onRequest.hint").resolved(in: locale)
        case .hide:
            return LocalizedStringResource("services.priceCard.mode.hide.hint").resolved(in: locale)
        }
    }

    /// The price as her page words it; nil for no price (the sessions alone then fill the line).
    private func priceWords(_ label: PriceLabel) -> String? {
        switch label {
        case .exact(let amount):
            formatters.money(amount)
        case .startingFrom(let amount):
            LocalizedStringResource("services.price.from", defaultValue: "From \(formatters.money(amount))")
                .resolved(in: locale)
        case .onRequest:
            LocalizedStringResource("services.priceCard.onRequest").resolved(in: locale)
        case .hidden:
            nil
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var text = ""
    @Previewable @State var display = PriceDisplay.show
    PriceCard(
        amount: .typed($text), display: $display, isNew: false,
        formatters: Formatters(locale: .current, timeZone: .current, currencyCode: "BRL"), idPrefix: "preview"
    )
    .padding()
    .background(Palette.bg)
}
#endif
