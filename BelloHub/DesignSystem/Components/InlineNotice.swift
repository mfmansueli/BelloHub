//
//  InlineNotice.swift
//  BelloHub
//

import SwiftUI

/// Notice level 3 (D125, DESIGN.md "Notice levels"): a tinted card for what blocks, is at risk or failed.
/// `.safety` (coral: allergies, contraindications, reactions), `.warning` (amber: a block, a conflict, something
/// that cannot be undone). `.info` (slate, as the approved prototype draws it, with an icon that says what about) is
/// for the client areas and the forms, and `.done` (sage, with a check) for what she has just kept, when it must stay
/// on screen (7E); anywhere else an explanation is a `StatusLine` and something to do is an
/// `ActionLine`. The icon is decorative; the title
/// carries the meaning. One size, the small one (title metaStrong, message meta, row padding): a card says "this
/// matters" by its tint, not by its size (NOTICE-1). At the accessibility text sizes the icon sits above the words, so
/// they keep the card's whole width: beside them it took about 30 pt, and long words broke inside themselves
/// ("consentimento|s", "überschneid|et"; SNAP-1's snapshots).
struct InlineNotice: View {
    enum Style {
        case safety
        case info
        case warning
        case done

        fileprivate var icon: Icon {
            switch self {
            case .safety, .warning: .alert
            case .info: .info
            case .done: .check
            }
        }

        fileprivate var foreground: Color {
            switch self {
            case .safety: Palette.coralText
            case .info: Palette.peachText
            case .warning: Palette.amberText
            case .done: Palette.sageText
            }
        }

        fileprivate var background: Color {
            switch self {
            case .safety: Palette.coralBg
            case .info: Palette.peachWash
            case .warning: Palette.amberBg
            case .done: Palette.sageWash
            }
        }
    }

    /// One short link under the words ("See in About Marina"), in the notice's own color.
    struct Action {
        let title: Text
        let identifier: String
        let perform: () -> Void
    }

    let style: Style
    let title: Text
    var message: Text?
    /// What the notice is about (a client, a document, a copy); nil is the style's own icon.
    var icon: Icon?
    var action: Action?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(style: Style, title: LocalizedStringKey, message: LocalizedStringKey? = nil, icon: Icon? = nil) {
        self.init(style: style, title: Text(title), message: message.map { Text($0) }, icon: icon)
    }

    /// For a title or a message with an argument (`Text(LocalizedStringResource(...))`), which a key cannot carry.
    init(style: Style, title: Text, message: Text? = nil, icon: Icon? = nil, action: Action? = nil) {
        self.style = style
        self.title = title
        self.message = message
        self.icon = icon
        self.action = action
    }

    var body: some View {
        layout {
            Image(icon: icon ?? style.icon)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(style.foreground)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                words
                if let action { link(action) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.row)
        .background(style.background, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        // With a link inside, the words stay one element and the link its own.
        .accessibilityElement(children: action == nil ? .combine : .contain)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            title.font(Typography.metaStrong).foregroundStyle(style.foreground)
                .fixedSize(horizontal: false, vertical: true)
            if let message {
                message.font(Typography.meta).foregroundStyle(style.foreground)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func link(_ action: Action) -> some View {
        Button(action: action.perform) {
            action.title
                .font(Typography.metaStrong)
                .underline()
                .foregroundStyle(style.foreground)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: Spacing.touchTarget, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(action.identifier)
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.sm))
    }
}
