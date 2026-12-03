//
//  WelcomeIntro.swift
//  BelloHub
//

import SwiftUI

/// What Welcome says under its sample record (D114): the lockup, the headline and the four rows on what the app does.
/// VoiceOver reads the headline (a header), then each row as one element: title, then line.
struct WelcomeIntro: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header.motionArrival(index: 1)
            Spacer().frame(height: Spacing.lg)
            features.motionArrival(index: 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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

    /// The app's row (ROW-1) with the icon tile in its area's color (as on Home's cards: 44 pt at the default size, the
    /// glyph at the body size); one element for VoiceOver: title, then the line.
    private func row(_ feature: WelcomeFeature) -> some View {
        ListRowContent(title: Text(feature.title)) {
            Image(icon: feature.icon)
                .iconFont(17)
                .foregroundStyle(feature.area.icon)
                // The tile grows with the glyph up to AX3 (`IconMetrics`), so a large glyph never spills out of it.
                .iconFrame(Spacing.touchTarget)
                .background(feature.area.wash, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                .accessibilityHidden(true)
        } details: {
            Text(feature.line).font(Typography.footnote)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("welcome.feature.\(feature.rawValue)")
    }
}

#Preview {
    WelcomeIntro().padding(.horizontal, Spacing.gutter).background(Palette.bg)
}
