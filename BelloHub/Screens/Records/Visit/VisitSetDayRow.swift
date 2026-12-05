//
//  VisitSetDayRow.swift
//  BelloHub
//

import SwiftUI

/// "Set visit day", in amber, on a visit whose day was never said (D163, V1).
struct VisitSetDayRow: View {
    let onSetDay: () -> Void

    var body: some View {
        Button(action: onSetDay) {
            HStack(spacing: Spacing.row) {
                Text("visitDetail.setDay")
                    .font(Typography.bodyStrong)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(icon: .forward).iconFont(13, weight: .semibold).accessibilityHidden(true)
            }
            .foregroundStyle(Palette.amberText)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
            .background(Palette.amberBg, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("visitDetail.setDayInline")
    }
}
