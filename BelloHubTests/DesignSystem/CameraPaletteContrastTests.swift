//
//  CameraPaletteContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The camera's controls and words sit over any picture. The worst point is a white picture under the wash, so each
/// wash is blended over white and what is drawn on it is measured there (CLAUDE.md section 5), with and without
/// Increase Contrast.
@MainActor
@Suite("CameraPalette contrast")
struct CameraPaletteContrastTests {
    private func over(_ wash: Color, picture: CGFloat, in appearance: Appearance) -> UIColor {
        var (red, green, blue, alpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(wash).resolvedColor(with: appearance.traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func mixed(_ value: CGFloat) -> CGFloat { value * alpha + picture * (1 - alpha) }
        return UIColor(red: mixed(red), green: mixed(green), blue: mixed(blue), alpha: 1)
    }

    private func ratio(_ color: Color, on background: UIColor, in appearance: Appearance) -> Double {
        ContrastRatio.between(UIColor(color).resolvedColor(with: appearance.traits), background)
    }

    @Test("Words over a white picture: 4.5:1, and 7:1 with Increase Contrast", arguments: Appearance.all)
    func words(appearance: Appearance) {
        let minimum = appearance.isIncreasedContrast ? 7 : 4.5
        let control = over(CameraPalette.control, picture: 1, in: appearance)
        let warning = over(CameraPalette.warning, picture: 1, in: appearance)
        let label = ratio(CameraPalette.label, on: control, in: appearance)
        let notice = ratio(CameraPalette.yellow, on: warning, in: appearance)
        #expect(label >= minimum, "label is \(label):1 in \(appearance.testDescription)")
        #expect(notice >= minimum, "the notice is \(notice):1 in \(appearance.testDescription)")
    }

    @Test("A control that is on: its icon 4.5:1 on its light disc", arguments: Appearance.all)
    func controlOn(appearance: Appearance) {
        let icon = ratio(CameraPalette.onControlOn, on: UIColor(CameraPalette.controlOn), in: appearance)
        #expect(icon >= 4.5)
    }

    @Test("Around the picture: words 4.5:1 (7:1 increased), ring and disc 3:1", arguments: Appearance.all)
    func surround(appearance: Appearance) {
        let black = UIColor(CameraPalette.surround)
        let minimum = appearance.isIncreasedContrast ? 7 : 4.5
        #expect(ratio(CameraPalette.note, on: black, in: appearance) >= minimum)
        #expect(ratio(CameraPalette.label, on: black, in: appearance) >= minimum)
        #expect(ratio(CameraPalette.yellow, on: black, in: appearance) >= 4.5)
        #expect(ratio(CameraPalette.ring, on: black, in: appearance) >= 3)
        let disc = ContrastRatio.between(UIColor(Palette.action).resolvedColor(with: appearance.traits), black)
        // The camera is always dark, so only the dark pair of the orange is drawn here.
        if appearance.isDark { #expect(disc >= 3) }
    }

    @Test("The level line shows on a white and on a black picture: its edge or the line itself is 3:1")
    func levelLine() {
        for color in [CameraPalette.label, CameraPalette.yellow] {
            #expect(ContrastRatio.between(UIColor(color), UIColor(CameraPalette.lineEdge)) >= 3)
        }
        #expect(ContrastRatio.between(UIColor(CameraPalette.lineEdge), .white) >= 3)
    }
}
