//
//  WelcomeLoopPageHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of every page of her booking site as the client's phone shows it in the welcome loop: the professional's
/// picture and business name, and the steps bar when the page is a step (`steps` long, `done` of them filled).
struct WelcomeLoopPageHeader: View {
    let sample: WelcomeLoopSample
    var steps = 0
    var done = 0
    let scale: WelcomeLoopScale

    var body: some View {
        VStack(alignment: .leading, spacing: scale(8)) {
            HStack(spacing: scale(7)) {
                Avatar(name: sample.business, id: sample.business, size: scale(22))
                Text(sample.business)
                    .font(WelcomeLoopTypography.sans(scale(11), weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(height: scale(22))
            if steps > 0 {
                HStack(spacing: scale(4)) {
                    ForEach(0..<steps, id: \.self) { step in
                        Capsule()
                            .fill(step < done ? Palette.action : Palette.hairline)
                            .frame(height: scale(3))
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, scale(8))
    }
}
