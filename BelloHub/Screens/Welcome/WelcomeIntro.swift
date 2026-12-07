//
//  WelcomeIntro.swift
//  BelloHub
//

import SwiftUI

/// The words under the welcome loop: the caption row with the pause button, the Bello Hub lockup and the headline.
struct WelcomeIntro: View {
    let viewModel: WelcomeLoopViewModel
    let mode: WelcomeLoopMode

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            WelcomeLoopCaptionRow(viewModel: viewModel, mode: mode)
                .padding(.bottom, Spacing.xs)
            // The lockup is the brand, not news: VoiceOver reads the headline, which names what the app is.
            BrandLockup(markSize: 40).accessibilityHidden(true)
            Text("onb.welcome.headline")
                .font(Typography.screenTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("welcome.headline")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    WelcomeIntro(viewModel: WelcomeLoopViewModel(), mode: .moving)
        .padding(.horizontal, Spacing.gutter)
        .background(Palette.bg)
}
