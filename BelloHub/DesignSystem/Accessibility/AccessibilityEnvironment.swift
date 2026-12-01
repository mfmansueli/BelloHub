//
//  AccessibilityEnvironment.swift
//  BelloHub
//

import SwiftUI
import UIKit

private struct AccessibilityOverridesKey: EnvironmentKey {
    static let defaultValue = AccessibilityOverrides()
}

extension EnvironmentValues {
    /// Set once at the root from the DEBUG launch hooks (`View+UITesting.swift`): the design system never reads launch
    /// options itself, because it depends on nothing above it.
    var accessibilityOverrides: AccessibilityOverrides {
        get { self[AccessibilityOverridesKey.self] }
        set { self[AccessibilityOverridesKey.self] = newValue }
    }

    /// Differentiate Without Color: state that rides on a color also gets a shape or a symbol (StatusChip, selection
    /// marks, the visit badges). The system setting or the test hook.
    var differentiatesWithoutColor: Bool {
        accessibilityDifferentiateWithoutColor || accessibilityOverrides.differentiateWithoutColor
    }

    /// Show Borders (Settings > Accessibility > Display & Text Size; iOS 26 renamed Button Shapes to it): text-only
    /// buttons get an underline and plain link rows an outline (`BelloButtonStyle`). `accessibilityShowBorders` is the
    /// iOS 26.1 name of the old `accessibilityShowButtonShapes`; the property keeps the old name for the hook.
    var showsButtonShapes: Bool {
        accessibilityShowBorders || accessibilityOverrides.buttonShapes
    }

    /// Prefer Cross-Fade Transitions: what slides becomes a fade (`MotionPolicy.allowsTravel`). SwiftUI's own value
    /// arrived in iOS 26.4; before it the UIKit one says the same. That one is main-actor isolated while environment
    /// getters are not; views read the environment on the main thread, so it is read there and never elsewhere.
    var prefersCrossFade: Bool {
        if accessibilityOverrides.crossFade { return true }
        if #available(iOS 26.4, *) { return accessibilityPrefersCrossFadeTransitions }
        guard Thread.isMainThread else { return false }
        return MainActor.assumeIsolated { UIAccessibility.prefersCrossFadeTransitions }
    }

    /// Reduce Transparency: the glass button levels turn into opaque fills (`BelloButtonStyle.SolidStyle`).
    var reducesTransparency: Bool {
        accessibilityReduceTransparency || accessibilityOverrides.reduceTransparency
    }

    /// Dim Flashing Lights: the capture flash is skipped (`CaptureFlash`); the haptic stays.
    var dimsFlashingLights: Bool {
        accessibilityDimFlashingLights || accessibilityOverrides.dimFlashingLights
    }

    /// Bold Text, as the typography reads it (`View.font(_ token:)`). The hook cannot just set `legibilityWeight`:
    /// each hosting controller (a navigation destination, a sheet) refills that value from its own traits, so a root
    /// override is lost one screen down (seen in `AccessibilitySettingsUITests`); a custom value is inherited.
    var typographyLegibilityWeight: LegibilityWeight? {
        accessibilityOverrides.boldText ? .bold : legibilityWeight
    }
}
