//
//  View+UITesting.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// UI tests launch the app with `-uiTesting` so transitions never race the assertions: it removes
    /// SwiftUI's own animations and tells the design system's motion kit to stand still. `-uiDark` also sets the
    /// appearance to dark, for screenshots; `-uiIncreaseContrast` and `-uiReduceMotion` stand in for the two
    /// accessibility settings in the accessibility audit (`AccessibilityAuditUITests`); `-uiAnimate` keeps the
    /// animations on for the UI tests that walk the animated paths (`MotionUITests`).
    ///
    /// The wave-5 hooks (CL-02, owned by AX-D) stand in for the settings a test cannot switch on the simulator:
    /// `-uiBoldText`, `-uiDifferentiateWithoutColor`, `-uiButtonShapes`, `-uiCrossFade`, `-uiDimFlashing`,
    /// `-uiReduceTransparency`
    /// (`AccessibilityOverrides`, read through `EnvironmentValues.typographyLegibilityWeight`,
    /// `differentiatesWithoutColor` and their siblings). Each only turns a setting on.
    /// Compiled out of Release builds: test hooks must not ship.
    func disablesAnimationsForUITests() -> some View {
        #if DEBUG
        transaction { transaction in
            if LaunchOptions.current.isMotionOff {
                transaction.animation = nil
            }
        }
        .environment(\.isMotionDisabled, LaunchOptions.current.isMotionOff)
        .environment(\.accessibilityOverrides, AccessibilityOverrides(
            boldText: LaunchOptions.current.uiBoldText,
            differentiateWithoutColor: LaunchOptions.current.uiDifferentiateWithoutColor,
            buttonShapes: LaunchOptions.current.uiButtonShapes,
            crossFade: LaunchOptions.current.uiCrossFade,
            dimFlashingLights: LaunchOptions.current.uiDimFlashing,
            reduceTransparency: LaunchOptions.current.uiReduceTransparency
        ))
        .transformEnvironment(\.legibilityWeight) { weight in
            // System-font text near the root bolds too. Only ever on: nil would hide the system's own Bold Text.
            if LaunchOptions.current.uiBoldText { weight = .bold }
        }
        .preferredColorScheme(LaunchOptions.current.uiDark ? .dark : nil)
        .background {
            if LaunchOptions.current.uiIncreaseContrast { HighContrastTraitOverride().frame(width: 0, height: 0) }
        }
        #else
        self
        #endif
    }
}
