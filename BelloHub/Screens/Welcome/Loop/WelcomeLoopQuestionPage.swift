//
//  WelcomeLoopQuestionPage.swift
//  BelloHub
//

import SwiftUI

/// The health form on the client's phone (WB-35): one question at a time; she ticks "Latex", which flies to the record
/// as the allergy flag.
struct WelcomeLoopQuestionPage: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            WelcomeLoopPageHeader(sample: sample, steps: 3, done: 1, scale: scale)
            Text(sample.questionStep)
                .font(WelcomeLoopTypography.sans(scale(10.5)))
                .foregroundStyle(Palette.ink2)
                .frame(height: scale(14))
                .padding(.bottom, scale(2))
            Text(sample.question)
                .font(WelcomeLoopTypography.serif(scale(19)))
                .foregroundStyle(Palette.ink)
                .frame(height: scale(21))
                .padding(.bottom, scale(10))
            VStack(spacing: 0) {
                ForEach(sample.options.indices, id: \.self) { index in
                    option(sample.options[index], isLatex: index == 1)
                        .overlay(alignment: .top) {
                            if index > 0 {
                                Rectangle().fill(Palette.hairline).frame(height: 1).padding(.leading, scale(12))
                            }
                        }
                }
            }
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: scale(14), style: .continuous))
            .clipShape(RoundedRectangle(cornerRadius: scale(14), style: .continuous))
            Spacer(minLength: 0)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
    }

    private func option(_ text: String, isLatex: Bool) -> some View {
        let highlight = isLatex ? WelcomeLoopTracks.frame(.latexHighlight, at: time).opacity : 0
        let check = WelcomeLoopTracks.frame(.latexCheck, at: time)
        return HStack {
            Text(text)
                .font(WelcomeLoopTypography.sans(scale(12)))
                .foregroundStyle(Palette.ink)
            Spacer(minLength: scale(4))
            if isLatex, check.isShown {
                Image(icon: .check)
                    .font(WelcomeLoopTypography.sans(scale(12), weight: .bold))
                    .foregroundStyle(Palette.roseDeepText)
                    .scaleEffect(check.scaleX)
                    .opacity(check.opacity)
            }
        }
        .padding(.horizontal, scale(12))
        .frame(height: scale(34))
        .background(Palette.selectionFill.opacity(highlight))
    }
}
