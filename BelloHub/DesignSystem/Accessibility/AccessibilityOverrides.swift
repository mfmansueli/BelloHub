//
//  AccessibilityOverrides.swift
//  BelloHub
//

/// Accessibility settings switched on by the app itself instead of by the system, for UI tests and screenshots: the
/// DEBUG launch hooks (`-uiBoldText`, `-uiDifferentiateWithoutColor`, `-uiButtonShapes`, `-uiCrossFade`,
/// `-uiDimFlashing`, `-uiReduceTransparency`) set them once at the root, because the simulator's own switches cannot
/// be driven from a test and SwiftUI's environment values for these settings are read-only. An override only ever
/// turns a setting on: the system setting is always honored too (`EnvironmentValues.differentiatesWithoutColor` and
/// the others are the OR of both). Release never sets one, so in a shipped build these are the system settings alone.
struct AccessibilityOverrides: Equatable, Sendable {
    var boldText = false
    var differentiateWithoutColor = false
    var buttonShapes = false
    var crossFade = false
    var dimFlashingLights = false
    var reduceTransparency = false
}
