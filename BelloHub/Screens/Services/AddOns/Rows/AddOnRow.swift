//
//  AddOnRow.swift
//  BelloHub
//

import SwiftUI

/// One add-on in the Add-ons block of Services (canvas L12): its name, then "+15 min · +$25 · with Brows" (what her page
/// shows, `AddOnLine`), and a grey line when it is switched off. One element for VoiceOver; the caller makes it the
/// button that opens the add-on and gives it the swipe and the long-press menu (switch off or on, delete, move).
struct AddOnRow: View {
    let addOn: AddOn
    /// What "Shows with" names (`AddOnRules.showsWithNames`); empty for every service.
    let showsWith: [String]
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: addOn.name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Text(spoken: details, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            if !addOn.isOffered {
                Text("addOns.row.off").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var details: String {
        AddOnLine.details(
            minutes: addOn.minutes, price: addOn.priceAmount, showsWith: showsWith, formatters: formatters,
            locale: locale
        )
        .joined(separator: " · ")
    }
}
