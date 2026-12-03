//
//  LastTimeOffer.swift
//  BelloHub
//

import SwiftUI

/// "Last time: Dry" with Use, at the top of an open field that is still empty (D163, R4). Dashed, because nothing is
/// written until she says so.
struct LastTimeOffer: View {
    let value: String
    let identifier: String
    let onUse: () -> Void

    @Environment(\.locale) private var locale

    private static let dash: [CGFloat] = [5, 4]

    var body: some View {
        LineWithAction(action: .button(Text("visitForm.lastTime.use"), identifier: identifier, perform: onUse)) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                Image(icon: .restore)
                    .iconFont(14, weight: .semibold)
                    .foregroundStyle(IconTile.Area.clients.icon)
                    .accessibilityHidden(true)
                Text(spoken: LocalizedStringResource(
                    "visitForm.lastTime", defaultValue: "Last time: \(BidiIsolate.wrap(value))"
                ), locale: locale)
                .font(Typography.meta)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Spacing.row)
        .padding(.vertical, Spacing.xs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay {
            RoundedRectangle(cornerRadius: Radius.option, style: .continuous)
                .strokeBorder(IconTile.Area.clients.icon, style: StrokeStyle(lineWidth: 1, dash: Self.dash))
        }
        .accessibilityElement(children: .contain)
    }
}
