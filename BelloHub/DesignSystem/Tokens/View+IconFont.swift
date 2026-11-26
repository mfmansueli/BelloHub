//
//  View+IconFont.swift
//  BelloHub
//

import SwiftUI

private struct IconFontModifier: ViewModifier {
    let size: CGFloat
    let weight: Font.Weight
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        content.font(.system(size: IconMetrics.scaled(size, for: dynamicTypeSize), weight: weight))
    }
}

private struct IconFrameModifier: ViewModifier {
    let width: CGFloat?
    let height: CGFloat?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        content.frame(
            width: width.map { IconMetrics.scaled($0, for: dynamicTypeSize) },
            height: height.map { IconMetrics.scaled($0, for: dynamicTypeSize) }
        )
    }
}

extension View {
    /// The font of an SF Symbol (or a glyph-like mark) that is `size` points at the default text size and grows with
    /// Dynamic Type up to AX3 (`IconMetrics`). Screens use this, never `.system(size:)`, which stays fixed while the
    /// text around it grows (the `loose_font_size` lint rule).
    func iconFont(_ size: CGFloat, weight: Font.Weight = .regular) -> some View {
        modifier(IconFontModifier(size: size, weight: weight))
    }

    /// The font of a symbol drawn at a share of a size that is already scaled (a `@ScaledMetric` disc, as in
    /// `ToastGlyph`): the size is used as it is, so the symbol keeps its proportion inside the disc.
    func scaledIconFont(_ size: CGFloat, weight: Font.Weight = .regular) -> some View {
        font(.system(size: size, weight: weight))
    }

    /// A square frame around an icon (a badge disc, a check circle) that grows with it.
    func iconFrame(_ side: CGFloat) -> some View {
        modifier(IconFrameModifier(width: side, height: side))
    }

    /// A frame around an icon that grows with it; nil keeps that dimension free (a column of icons with one width).
    func iconFrame(width: CGFloat?, height: CGFloat? = nil) -> some View {
        modifier(IconFrameModifier(width: width, height: height))
    }
}
