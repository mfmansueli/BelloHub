//
//  ClientModeHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of every client mode screen (F9b, D240): who the iPhone is for and how it ends ("For Ana · Hand back at
/// the end"), so the client knows it is hers for now and nothing else of the app is reachable. "Hand back" is her way
/// out at any moment; it asks for her Face ID.
struct ClientModeHeader: View {
    let firstName: String
    let onHandBack: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: Spacing.row) {
            Image(icon: .user)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .accessibilityHidden(true)
            // One line at every size (F9, #13): the whole sentence while it fits, else only "For Ana"; at AX3 the
            // sentence took three lines, a fifth of each step, before the question. "Hand back" stays beside it.
            ViewThatFits(in: .horizontal) {
                headerText(LocalizedStringResource(
                    "clientMode.header", defaultValue: "For \(BidiIsolate.wrap(firstName)) · Hand back at the end"
                ))
                headerText(LocalizedStringResource(
                    "clientMode.header.short", defaultValue: "For \(BidiIsolate.wrap(firstName))"
                ))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("clientMode.header")
            Button(action: onHandBack) {
                Text("clientMode.handBack")
                    .frame(minHeight: Spacing.touchTarget)
            }
            .buttonStyle(.belloLink)
            .accessibilityHint(Text("clientMode.handBack.hint"))
            .accessibilityIdentifier("clientMode.handBack")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.xs)
        .background(IconTile.Area.forms.wash)
    }

    private func headerText(_ words: LocalizedStringResource) -> some View {
        Text(spoken: words, locale: locale)
            .font(Typography.metaStrong)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
    }
}
