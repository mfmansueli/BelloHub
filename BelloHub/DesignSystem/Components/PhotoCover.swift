//
//  PhotoCover.swift
//  BelloHub
//

import SwiftUI

/// A cover of one or more photos as wide as the screen, up to its top edge, with words over its dark end (D161, D163):
/// the record's and the visit's. In dark the photo melts into the page; in light it ends in two rounded corners. The
/// words keep their contrast on any photo (`CoverPalette`).
struct PhotoCover<Photo: View, Words: View>: View {
    /// The bar above, plus how far she pulls the page down: the photo goes up to the edge behind both.
    let topInset: CGFloat
    @ViewBuilder let photo: Photo
    @ViewBuilder let words: Words

    @Environment(\.colorScheme) private var colorScheme

    private static var photoHeight: CGFloat { 300 }

    var body: some View {
        words
            .padding(.bottom, Spacing.lg)
            .background(alignment: .bottom) { wordsShade }
            .frame(maxWidth: .infinity, minHeight: Self.photoHeight, alignment: .bottom)
            .background {
                photo
                    .overlay(alignment: .top) { barShade.allowsHitTesting(false) }
                    .mask { photoEnd }
                    .padding(.top, -topInset)
            }
            .mask { coverShape.padding(.top, -topInset) }
    }

    /// Behind the status bar and the bar's buttons.
    private var barShade: some View {
        LinearGradient(
            colors: [CoverPalette.shade.opacity(CoverPalette.barOpacity), CoverPalette.shade.opacity(0)],
            startPoint: .top, endPoint: .bottom
        )
        .frame(height: CoverPalette.rise)
    }

    /// As tall as the words plus its rise, whatever the text size, so no word is ever on the bare photo. In dark it
    /// ends softly under the last word, with the photo.
    private var wordsShade: some View {
        let shade = CoverPalette.shade.opacity(CoverPalette.wordsOpacity)
        let clear = CoverPalette.shade.opacity(0)
        return VStack(spacing: 0) {
            LinearGradient(colors: [clear, shade], startPoint: .top, endPoint: .bottom)
                .frame(height: CoverPalette.rise)
            shade
            LinearGradient(
                colors: [shade, colorScheme == .dark ? clear : shade], startPoint: .top, endPoint: .bottom
            )
            .frame(height: Spacing.lg)
        }
        .padding(.top, -CoverPalette.rise)
        .allowsHitTesting(false)
    }

    /// In dark the photo melts into the page; in light it stays whole to its rounded corners.
    private var photoEnd: some View {
        VStack(spacing: 0) {
            Rectangle()
            LinearGradient(
                colors: [.black, colorScheme == .dark ? .clear : .black], startPoint: .top, endPoint: .bottom
            )
            .frame(height: CoverPalette.rise)
        }
    }

    private var coverShape: UnevenRoundedRectangle {
        let corner = colorScheme == .dark ? 0 : Radius.hero
        return UnevenRoundedRectangle(
            bottomLeadingRadius: corner, bottomTrailingRadius: corner, style: .continuous
        )
    }
}
