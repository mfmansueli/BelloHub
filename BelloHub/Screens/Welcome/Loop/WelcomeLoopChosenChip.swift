//
//  WelcomeLoopChosenChip.swift
//  BelloHub
//

import SwiftUI

/// A chosen answer as her booking site draws it: the selection wash with an ink edge. The slot she taps and the answer
/// she ticks fly to the record as this chip.
struct WelcomeLoopChosenChip: View {
    let text: String
    let fontSize: CGFloat
    let scale: WelcomeLoopScale

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: scale(9), style: .continuous)
        Text(text)
            .font(WelcomeLoopTypography.sans(scale(fontSize), weight: .semibold).monospacedDigit())
            .foregroundStyle(Palette.selectionInk)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, scale(8))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.selectionFill, in: shape)
            .overlay(shape.strokeBorder(Palette.selectionInk, lineWidth: scale(1.5)))
    }
}
