//
//  FloatingBrandMark.swift
//  BelloHub
//

import SwiftUI

/// The brand icon as the star of a hero (D178): `BrandMark` with a soft orange glow under it, a gloss that crosses it
/// now and then and, when `floats`, a slow float. No ring or halo behind it (owner, canvas v4). Decorative, like
/// `BrandMark`: the words beside it say what it is.
struct FloatingBrandMark: View {
    var size: CGFloat = 96
    var floats = true

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: size * BrandIconGeometry.cornerRatio, style: .continuous)
    }

    var body: some View {
        let mark = BrandMark(size: size)
            .glossSweep(in: shape)
            .shadow(color: ProPalette.iconGlow, radius: size / 5, y: size / 10)
        if floats {
            mark.gentleFloat()
        } else {
            mark
        }
    }
}

#Preview {
    HStack(spacing: Spacing.lg) {
        FloatingBrandMark(size: 96)
        FloatingBrandMark(size: 38, floats: false)
    }
    .padding()
    .background(Palette.bg)
}
