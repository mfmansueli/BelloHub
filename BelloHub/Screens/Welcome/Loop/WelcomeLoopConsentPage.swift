//
//  WelcomeLoopConsentPage.swift
//  BelloHub
//

import SwiftUI

/// The consent on the client's phone (D191): her name, "I have read and agree" ticked, and the pad where she signs
/// with her finger; the ink appears as the finger draws it.
struct WelcomeLoopConsentPage: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            WelcomeLoopPageHeader(sample: sample, scale: scale)
            Text(sample.consentTitle)
                .font(WelcomeLoopTypography.serif(scale(17)))
                .foregroundStyle(Palette.ink)
                .frame(height: scale(19))
                .padding(.bottom, scale(4))
            Text(sample.consentLine)
                .font(WelcomeLoopTypography.sans(scale(10.5)))
                .foregroundStyle(Palette.ink2)
                .frame(height: scale(14))
                .padding(.bottom, scale(8))
            Text(sample.fullName)
                .font(WelcomeLoopTypography.sans(scale(9.5), weight: .semibold))
                .foregroundStyle(Palette.ink2)
                .frame(height: scale(12))
                .padding(.bottom, scale(3))
            field
            agree
            pad
            Spacer(minLength: 0)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
    }

    private var field: some View {
        let shape = RoundedRectangle(cornerRadius: scale(8), style: .continuous)
        return Text(sample.client)
            .font(WelcomeLoopTypography.sans(scale(11.5)))
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, scale(8))
            .frame(maxWidth: .infinity, minHeight: scale(26), maxHeight: scale(26), alignment: .leading)
            .background(Palette.surface, in: shape)
            .overlay(shape.strokeBorder(Palette.fieldBorder, lineWidth: 1))
            .padding(.bottom, scale(7))
    }

    private var agree: some View {
        HStack(spacing: scale(6)) {
            Image(icon: .check)
                .font(WelcomeLoopTypography.sans(scale(8), weight: .bold))
                .foregroundStyle(Palette.onAction)
                .frame(width: scale(15), height: scale(15))
                .background(Palette.action, in: RoundedRectangle(cornerRadius: scale(4), style: .continuous))
            Text(sample.agree)
                .font(WelcomeLoopTypography.sans(scale(11)))
                .foregroundStyle(Palette.ink)
        }
        .frame(height: scale(15))
        .padding(.bottom, scale(7))
    }

    private var pad: some View {
        let shape = RoundedRectangle(cornerRadius: scale(10), style: .continuous)
        let ink = WelcomeLoopTracks.frame(.signatureInk, at: time)
        let size = WelcomeLoopSignature.size
        return ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(Palette.hairline)
                .frame(height: 1)
                .padding(.horizontal, scale(10))
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, scale(16))
            Text(sample.signHint)
                .font(WelcomeLoopTypography.sans(scale(9.5)))
                .foregroundStyle(Palette.ink2)
                .padding(.leading, scale(8))
                .padding(.bottom, scale(3))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            if ink.isShown {
                // Drawn left to right and mirrored as a whole in right to left, so the ink follows the finger.
                WelcomeLoopSignatureShape()
                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: scale(2.6), lineCap: .round, lineJoin: .round))
                    .mask(alignment: .leading) {
                        Rectangle().frame(width: max(scale(size.width + CGFloat(ink.dx)), 0))
                    }
                    .frame(width: scale(size.width), height: scale(size.height))
                    .environment(\.layoutDirection, .leftToRight)
                    .scaleEffect(x: scale.isRightToLeft ? -1 : 1)
                    .opacity(ink.opacity)
                    .padding(.leading, scale(8))
                    .padding(.top, scale(4))
            }
        }
        .frame(height: scale(66))
        .background(Palette.surface, in: shape)
        .overlay {
            let dash = StrokeStyle(lineWidth: scale(1.5), dash: [scale(4), scale(3)])
            shape.strokeBorder(Palette.fieldBorder, style: dash)
        }
    }
}
