//
//  InlineNotice.swift
//  BelloHub
//

import SwiftUI

/// Notice level 3 (D125, DESIGN.md "Notice levels"): a tinted card for what blocks, is at risk or failed.
/// `.safety` (coral: allergies, contraindications, reactions), `.warning` (amber: a block, a conflict, something
/// that cannot be undone). `.info` (sage) is left only in the client areas their packages are rebuilding; anywhere
/// else an explanation is a `StatusLine` and something to do is an `ActionLine`. The icon is decorative; the title
/// carries the meaning. One size, the small one (title metaStrong, message meta, row padding): a card says "this
/// matters" by its tint, not by its size (NOTICE-1). At the accessibility text sizes the icon sits above the words, so
/// they keep the card's whole width: beside them it took about 30 pt, and long words broke inside themselves
/// ("consentimento|s", "überschneid|et"; SNAP-1's snapshots).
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

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(style: Style, title: LocalizedStringKey, message: LocalizedStringKey? = nil) {
        self.init(style: style, title: Text(title), message: message.map { Text($0) })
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
                .iconFont(15, weight: .semibold)
                .foregroundStyle(style.foreground)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                title.font(Typography.metaStrong).foregroundStyle(style.foreground)
                    .fixedSize(horizontal: false, vertical: true)
                if let message {
                    message.font(Typography.meta).foregroundStyle(style.foreground)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.row)
        .background(style.background, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.sm))
    }
}
