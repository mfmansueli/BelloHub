//
//  ServiceBadge.swift
//  BelloHub
//

import SwiftUI

/// A small chip under a service's name for what warns: a service that is off, contraindications. Not a button. Always a
/// word, never color alone; the two styles use text-on-wash pairs the palette tests measure.
struct ServiceBadge: View {
    enum Style {
        /// Something the service warns about.
        case caution
        /// The service is switched off.
        case inactive

        fileprivate var foreground: Color {
            switch self {
            case .caution: Palette.coralText
            case .inactive: Palette.amberText
            }
        }

        fileprivate var background: Color {
            switch self {
            case .caution: Palette.coralBg
            case .inactive: Palette.amberBg
            }
        }
    }

    let text: Text
    let style: Style

    var body: some View {
        text
            .font(Typography.footnoteStrong)
            .foregroundStyle(style.foreground)
            .padding(.horizontal, Spacing.row)
            .padding(.vertical, Spacing.xs + Spacing.xxs)
            .background(style.background, in: Capsule())
    }
}
