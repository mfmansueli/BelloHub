//
//  ClientModeHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of every client mode screen (F9b, D240): who the iPhone is for and how it ends ("For Ana · Hand back at the
/// end"), so the client knows it is hers for now and nothing else of the app is reachable. "Hand back" is her way out at
/// any moment; it asks for her Face ID.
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
            Text(spoken: LocalizedStringResource(
                "clientMode.header", defaultValue: "For \(BidiIsolate.wrap(firstName)) · Hand back at the end"
            ), locale: locale)
            .font(Typography.metaStrong)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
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
}
