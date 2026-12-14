//
//  IconAboveLabelStyle.swift
//  BelloHub
//

import SwiftUI

/// A label with its icon beside its words, or above them when they need the room (`mayGoAbove`). `BelloButtonStyle`
/// allows it at the accessibility text sizes, so the words get the button's whole width: beside the icon German "Als
/// abgeschlossen markieren" broke inside "abgeschlossen" (SNAP-1's snapshots). Only then: a label that fits on one
/// line beside its icon keeps it there ("+ Add" over a section at the largest size, CV-SO6, FD-43).
struct IconAboveLabelStyle: LabelStyle {
    let mayGoAbove: Bool

    func makeBody(configuration: Configuration) -> some View {
        if mayGoAbove {
            // The first that fits whole on one line wins; the stacked one is what is left when the words need it.
            ViewThatFits(in: .horizontal) {
                beside(configuration)
                VStack(spacing: Spacing.xxs) {
                    configuration.icon
                    configuration.title
                }
            }
        } else {
            beside(configuration)
        }
    }

    private func beside(_ configuration: Configuration) -> some View {
        HStack(spacing: Spacing.sm) {
            configuration.icon
            configuration.title
        }
    }
}
