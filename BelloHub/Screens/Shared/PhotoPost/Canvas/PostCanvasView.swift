//
//  PostCanvasView.swift
//  BelloHub
//

import SwiftUI

/// The post itself (D143j), drawn at its real size in pixels: the preview shows it scaled down and the shared picture
/// is this same view, so what she sees is what she publishes. Nothing in it follows the iPhone's settings.
struct PostCanvasView: View {
    let page: PostPage

    private var direction: LayoutDirection { page.isRightToLeft ? .rightToLeft : .leftToRight }

    var body: some View {
        ZStack(alignment: .topLeading) {
            page.palette.paper
            if page.layout.title != .zero { title }
            ForEach(page.layout.slots, id: \.photo) { slot in
                PostPhotoTile(page: page, slot: slot, direction: direction)
            }
            if let line = page.layout.dividerX { divider(at: line) }
            if page.count > 1, let slot = page.layout.slots.first { slideMarks(in: slot.clip) }
            footer
        }
        .frame(width: page.layout.size.width, height: page.layout.size.height, alignment: .topLeading)
        .clipped()
        // The frames are already mirrored; only the words follow the reading direction.
        .environment(\.layoutDirection, .leftToRight)
        .environment(\.locale, page.locale)
        .environment(\.colorScheme, .light)
        .environment(\.dynamicTypeSize, .large)
        .lineSpacing(0)
    }

    // MARK: - Title

    private var title: some View {
        let room = page.layout.title
        let subtitleRoom = page.subtitle == nil ? 0 : PostTypography.subtitleSize * 1.6
        let size = PostTextFit.size(
            for: page.title, in: CGSize(width: room.width, height: room.height - subtitleRoom),
            sizes: PostTypography.titleSizes, maxLines: 3, font: PostTypography.measuredTitle
        )
        return VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: page.title)
                .font(PostTypography.title(size))
                .foregroundStyle(page.palette.ink)
                .minimumScaleFactor(0.4)
            if let subtitle = page.subtitle {
                Text(verbatim: subtitle)
                    .font(PostTypography.text(PostTypography.subtitleSize))
                    .foregroundStyle(page.palette.ink2)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(width: room.width, height: room.height, alignment: .leading)
        .environment(\.layoutDirection, direction)
        .offset(x: room.minX, y: room.minY)
    }

    // MARK: - Split and carousel

    private func divider(at line: CGFloat) -> some View {
        let area = page.layout.slots.reduce(CGRect.null) { $0.union($1.clip) }
        return ZStack {
            Rectangle().frame(width: PostMetrics.dividerWidth)
            Circle().frame(width: PostMetrics.dividerKnob, height: PostMetrics.dividerKnob)
        }
        .foregroundStyle(PostPalette.divider)
        .frame(width: PostMetrics.dividerKnob, height: area.height)
        .offset(x: line - PostMetrics.dividerKnob / 2, y: area.minY)
    }

    /// "1/2" at the top and, on every slide but the last, the hint that there is more.
    private func slideMarks(in clip: CGRect) -> some View {
        VStack(alignment: .trailing) {
            pill {
                Text(verbatim: "\(page.number.formatted(.number.locale(page.locale)))/"
                    + page.count.formatted(.number.locale(page.locale)))
            }
            Spacer(minLength: 0)
            if page.number < page.count {
                pill {
                    HStack(spacing: PostMetrics.markGap) {
                        Text("photoPost.swipe")
                        Image(icon: .arrowForward)
                    }
                }
            }
        }
        .padding(PostMetrics.labelInset)
        .frame(width: clip.width, height: clip.height, alignment: .trailing)
        .environment(\.layoutDirection, direction)
        .offset(x: clip.minX, y: clip.minY)
    }

    private func pill(@ViewBuilder _ content: () -> some View) -> some View {
        content()
            .font(PostTypography.text(PostTypography.pillSize, weight: .bold))
            .foregroundStyle(PostPalette.scrimInk)
            .padding(.horizontal, PostMetrics.labelPadding.width)
            .padding(.vertical, PostMetrics.labelPadding.height)
            .background(PostPalette.scrim, in: Capsule())
            .fixedSize()
    }

    // MARK: - Footer

    private var footer: some View {
        let room = page.layout.footer
        return HStack(spacing: PostMetrics.footerGap) {
            FittedPostName(lines: page.signature, color: page.palette.ink2, height: room.height)
            if page.showsMark {
                HStack(spacing: PostMetrics.markGap) {
                    BrandMark(size: PostMetrics.mark)
                    // The brand's name is the same in every language.
                    Text(verbatim: "Bello Hub")
                        .font(PostTypography.text(PostTypography.footerSizes[0], weight: .bold))
                        .foregroundStyle(page.palette.ink2)
                }
                .fixedSize()
                .environment(\.layoutDirection, .leftToRight)
            }
        }
        .frame(width: room.width, height: room.height)
        .environment(\.layoutDirection, direction)
        .offset(x: room.minX, y: room.minY)
    }
}
