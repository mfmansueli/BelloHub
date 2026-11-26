//
//  WinBackStrip.swift
//  BelloHub
//

import SwiftUI

/// "Not back in 2+ months: 3 clients", a button to the Win back screen (2.8, the follow-up queue on "Not back"),
/// where each of them has a message ready (CLI-07).
struct WinBackStrip: View {
    /// How many, with what she calls the people she serves: "3 clients", "1 patient" (`ClientTerm.countText`).
    let counted: String
    let onOpen: () -> Void
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    /// At accessibility sizes the icon goes above the text: beside it, the text got a column 240 pt wide and the strip
    /// grew past 400 pt, pushing the first client out of the screen (found by the AX5 audit in German).
    private var layout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.row))
    }

    var body: some View {
        Button(action: onOpen) { label }
            .buttonStyle(.plain)
            .padding(.horizontal, Spacing.gutter)
            .accessibilityIdentifier("clients.winBack")
    }

    private var label: some View {
        layout {
            Image(icon: .repeatArrows)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Palette.peachText)
                .accessibilityHidden(true)
            Text(LocalizedStringResource(
                "clients.winBack.due", defaultValue: "Not back in 2+ months: \(BidiIsolate.wrap(counted))"
            ).localized(in: locale))
                .font(Typography.meta)
                .foregroundStyle(Palette.peachText)
                .motionNumber(counted)
                .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize {
                Image(icon: .forward)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.peachText)
                    .accessibilityHidden(true)
            }
        }
        .padding(Spacing.md)
        .frame(minHeight: Spacing.touchTarget)
        .background(Palette.peachWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text("clients.winBack.hint"))
    }
}

#Preview {
    WinBackStrip(counted: "3 clients", onOpen: {})
}
