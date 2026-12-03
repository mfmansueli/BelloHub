//
//  PostTemplateButton.swift
//  BelloHub
//

import SwiftUI

/// One template of the strip.
struct PostTemplateButton: View {
    let template: PostTemplate
    let photoCount: Int
    let isSelected: Bool
    let action: () -> Void

    private static let height: CGFloat = 64

    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.locale) private var locale

    /// The arrangement, not the shape she chose: 4:5 keeps the drawings narrow, so a pair's five templates fit the
    /// iPhone's width. Story is drawn tall, the only shape its photos are stacked in.
    private var layout: PostLayout {
        PostLayout.make(
            template, format: template == .story ? .story : .feed, photoCount: max(template.minimumPhotos, min(photoCount, 4)),
            isRightToLeft: layoutDirection == .rightToLeft
        )
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.xs) {
                drawing
                Text(template.title.localized(in: locale))
                    .font(Typography.caption)
                    .foregroundStyle(isSelected ? Palette.ink : Palette.ink2)
                    .fixedSize()
            }
            .frame(minWidth: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(template.title.localized(in: locale)))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("photoPost.template.\(template.rawValue)")
    }

    private var drawing: some View {
        let layout = layout
        let scale = Self.height / layout.size.height
        let palette: PostPalette = template == .dark ? .dark : .light
        let shape = RoundedRectangle(cornerRadius: Radius.block, style: .continuous)
        return Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(palette.paper))
            for slot in layout.slots {
                let rect = slot.clip.applying(CGAffineTransform(scaleX: scale, y: scale))
                context.fill(Path(rect), with: .color(slot.labelAtEnd ? palette.ink : palette.ink2))
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .frame(width: layout.size.width * scale, height: Self.height)
        .clipShape(shape)
        .overlay { shape.strokeBorder(Palette.hairline, lineWidth: 1) }
        .padding(Spacing.xs)
        .overlay {
            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                .strokeBorder(Palette.selectionInk, lineWidth: 2)
                .opacity(isSelected ? 1 : 0)
        }
        .accessibilityHidden(true)
    }
}
