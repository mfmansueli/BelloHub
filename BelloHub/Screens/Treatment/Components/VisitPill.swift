//
//  VisitPill.swift
//  BelloHub
//

import SwiftUI

/// The service or the plan of the visit, under the client's name (D163, R7): its words in a pill that opens its sheet,
/// with a chevron while it can change. With no mark of its own it stays one clear target for a gloved finger.
struct VisitPill: View {
    let title: String
    var canChange = true
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                Text(verbatim: title)
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if canChange {
                    Image(icon: .chevronDown)
                        .iconFont(12, weight: .semibold)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .frame(minHeight: Spacing.touchTarget)
            .background(Palette.roundFill, in: shape)
            .overlay { shape.strokeBorder(Palette.roundEdge, lineWidth: 1) }
            .contentShape(shape)
        }
        .buttonStyle(.belloRow)
        .disabled(!canChange)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Radius.hero, style: .continuous) }
}
