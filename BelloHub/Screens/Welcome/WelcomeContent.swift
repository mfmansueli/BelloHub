//
//  WelcomeContent.swift
//  BelloHub
//

import SwiftUI

/// Everything Welcome shows above its buttons (layout B, D114): the sample record, the lockup and the headline, then
/// the four rows. The spacers take what the screen has left, so on a tall iPhone the blocks spread out and on a short
/// one they close up; `WelcomeFitTests` lays this out on an iPhone SE and a 390 x 844 iPhone in every localization.
struct WelcomeContent: View {
    /// The sample record steps aside where the screen is too short for it (`WelcomeView`).
    var showsCard = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if showsCard {
                WelcomeSampleCard().motionArrival(index: 0)
                Spacer(minLength: Spacing.md)
            } else {
                // Without the record the rest is centered in the room it leaves, instead of hanging from the top.
                Spacer(minLength: 0)
            }
            header.motionArrival(index: 1)
            Spacer().frame(height: Spacing.lg)
            features.motionArrival(index: 2)
            // The buttons' bar has its own top padding: a small gap here is enough to end the rows.
            Spacer(minLength: Spacing.sm)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.gutter)
        .padding(.top, Spacing.sm)
    }

    /// The lockup is the brand, not news: VoiceOver starts at the headline, which names what the app is.
    private var header: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            BrandLockup(markSize: 40).accessibilityHidden(true)
            Text("onb.welcome.headline")
                .font(Typography.screenTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("welcome.headline")
        }
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            ForEach(WelcomeFeature.allCases) { feature in
                row(feature)
            }
        }
    }

    /// The app's row (ROW-1) with the app's rose icon tile (as on Home's cards: 44 pt, the glyph at the body size);
    /// one element for VoiceOver: title, then the line.
    private func row(_ feature: WelcomeFeature) -> some View {
        ListRowContent(title: Text(feature.title)) {
            Image(icon: feature.icon)
                .iconFont(17)
                .foregroundStyle(Palette.roseDeepText)
                .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                .background(Palette.roseWash, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                .accessibilityHidden(true)
        } details: {
            Text(feature.line).font(Typography.footnote)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("welcome.feature.\(feature.rawValue)")
    }
}

#Preview {
    WelcomeContent().background(Palette.bg)
}
