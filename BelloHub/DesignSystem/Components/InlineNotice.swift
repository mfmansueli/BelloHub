//
//  InlineNotice.swift
//  BelloHub
//

import SwiftUI

/// A tinted card inside a screen: `.safety` (coral: allergies, contraindications, reactions),
/// `.info` (sage) or `.warning` (amber). The icon is decorative; the title carries the meaning. `isCompact` sets the
/// title a size smaller in a tighter card, for a screen that must fit on one page (the paywall on a small screen).
/// At the accessibility text sizes the icon sits above the words, so they keep the card's whole width: beside them it
/// took about 30 pt, and long words broke inside themselves ("consentimento|s", "überschneid|et"; SNAP-1's snapshots).
struct InlineNotice: View {
    enum Style {
        case safety
        case info
        case warning

        fileprivate var icon: Icon {
            switch self {
            case .safety, .warning: .alert
            case .info: .info
            }
        }

        fileprivate var foreground: Color {
            switch self {
            case .safety: Palette.coralText
            case .info: Palette.sageText
            case .warning: Palette.amberText
            }
        }

        fileprivate var background: Color {
            switch self {
            case .safety: Palette.coralBg
            case .info: Palette.sageWash
            case .warning: Palette.amberBg
            }
        }
    }

    let style: Style
    let title: Text
    var message: Text?
    var isCompact = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(style: Style, title: LocalizedStringKey, message: LocalizedStringKey? = nil, isCompact: Bool = false) {
        self.init(style: style, title: Text(title), message: message.map { Text($0) })
        self.isCompact = isCompact
    }

    /// For a title or a message with an argument (`Text(LocalizedStringResource(...))`), which a key cannot carry.
    init(style: Style, title: Text, message: Text? = nil) {
        self.style = style
        self.title = title
        self.message = message
    }

    var body: some View {
        layout {
            Image(icon: style.icon)
                .iconFont(17, weight: .semibold)
                .foregroundStyle(style.foreground)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                title.font(isCompact ? Typography.metaStrong : Typography.bodyStrong).foregroundStyle(style.foreground)
                if let message {
                    message.font(Typography.meta).foregroundStyle(style.foreground)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(isCompact ? Spacing.row : Spacing.md)
        .background(style.background, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.row))
    }
}
