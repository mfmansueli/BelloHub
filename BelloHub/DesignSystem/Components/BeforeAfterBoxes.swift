//
//  BeforeAfterBoxes.swift
//  BelloHub
//

import SwiftUI

/// The two boxes of a change: what it says on the sunken gray, an arrow, and what it will say. The second box holds a
/// text (`BeforeAfterView` is the read-only block) or a field she can type in.
struct BeforeAfterBoxes<After: View>: View {
    let beforeTitle: String
    let before: String
    let afterTitle: String
    /// The words of the second box, which decide with the first's whether both stand side by side.
    let afterText: String
    /// A control that needs the whole width.
    var stacks = false
    var isFocused = false
    var beforeIdentifier = ""
    var look = BeforeAfterView.AfterLook.outlined
    @ViewBuilder let after: After

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight
    @ScaledMetric(relativeTo: .subheadline) private var arrowSide: CGFloat = 18

    var body: some View {
        BeforeAfterLayout(
            column: column, arrowSide: arrowSide, stacks: stacks || dynamicTypeSize.isAccessibilitySize
        ) {
            box(beforeTitle, ink: Palette.ink2) {
                Text(verbatim: before)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .background(Palette.sunken, in: shape)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(beforeIdentifier)
            arrow
            box(afterTitle, ink: look == .change ? Palette.sageText : Palette.ink2) { after }
                .background(look == .change ? Palette.sageWash : Palette.sunken, in: shape)
                .overlay {
                    if look == .outlined { shape.strokeBorder(outline, lineWidth: 1.5) }
                }
        }
    }

    // MARK: - Parts

    private func box(_ title: String, ink: Color, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: title)
                .font(Typography.footnoteStrong)
                .foregroundStyle(ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            content()
        }
        .padding(Spacing.row)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// Follows the reading direction beside the boxes, and points down between stacked ones.
    private var arrow: some View {
        GeometryReader { place in
            Image(icon: place.size.width > place.size.height ? .moveDown : .arrowForward)
                .iconFont(14, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .frame(width: place.size.width, height: place.size.height)
        }
        .accessibilityHidden(true)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
    }

    /// The border every input takes while she types (`fieldBorder`).
    private var outline: Color { isFocused ? Palette.roseText : Palette.selectionInk }

    private var column: CGFloat {
        let plain = Typography.meta.widestWord(
            of: WordFitLayout.words(of: before), at: dynamicTypeSize, legibilityWeight: legibilityWeight
        )
        let strong = Typography.metaStrong.widestWord(
            of: WordFitLayout.words(of: afterText), at: dynamicTypeSize, legibilityWeight: legibilityWeight
        )
        let titles = Typography.footnoteStrong.widestWord(
            of: WordFitLayout.words(of: beforeTitle) + WordFitLayout.words(of: afterTitle), at: dynamicTypeSize,
            legibilityWeight: legibilityWeight
        )
        return max(plain, strong, titles) + 2 * Spacing.row
    }
}
