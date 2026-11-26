//
//  AccessibilitySettingsSnapshot.swift
//  BelloHub
//

import SwiftUI

/// The iOS accessibility settings the app can see, read from the view's environment when she opens Accessibility
/// feedback (wave 5 AX-S). Only what helps support reproduce a barrier; Voice Control and Grayscale have no public
/// signal, and Prefer Cross-Fade Transitions reaches SwiftUI only from iOS 26.4, so they are not listed and she can
/// add them in her own words.
struct AccessibilitySettingsSnapshot: Equatable, Sendable {
    var voiceOver = false
    var switchControl = false
    var dynamicTypeSize: DynamicTypeSize = .large
    var boldText = false
    var increaseContrast = false
    var reduceMotion = false
    var reduceTransparency = false
    var differentiateWithoutColor = false
    var invertColors = false
    var buttonShapes = false
    var dimFlashingLights = false
    var darkMode = false

    /// One line of the list, in the order iOS Settings > Accessibility shows them (vision first, then motion).
    enum Setting: String, CaseIterable, Sendable {
        case voiceOver, largerText, boldText, buttonShapes, increaseContrast, reduceTransparency
        case differentiateWithoutColor, invertColors, darkMode, reduceMotion, dimFlashingLights
        case switchControl
    }

    /// The settings that are on, in `Setting`'s order. Larger Text counts only when the size differs from the
    /// system default (`.large`), smaller sizes included.
    var settingsInUse: [Setting] {
        Setting.allCases.filter(isOn)
    }

    /// The short code support reads for a text size ("AX3", "XL"); nil for the default size.
    static func sizeCode(_ size: DynamicTypeSize) -> String? {
        sizeCodes[size] ?? (size == .large ? nil : "?")
    }

    private static let sizeCodes: [DynamicTypeSize: String] = [
        .xSmall: "XS", .small: "S", .medium: "M", .xLarge: "XL", .xxLarge: "XXL", .xxxLarge: "XXXL",
        .accessibility1: "AX1", .accessibility2: "AX2", .accessibility3: "AX3", .accessibility4: "AX4",
        .accessibility5: "AX5"
    ]

    /// The switch behind each setting; Larger Text is the size instead, so it is not in here.
    private var switches: [Setting: Bool] {
        [
            .voiceOver: voiceOver, .switchControl: switchControl, .boldText: boldText,
            .increaseContrast: increaseContrast, .reduceMotion: reduceMotion, .reduceTransparency: reduceTransparency,
            .differentiateWithoutColor: differentiateWithoutColor, .invertColors: invertColors,
            .buttonShapes: buttonShapes, .dimFlashingLights: dimFlashingLights, .darkMode: darkMode
        ]
    }

    private func isOn(_ setting: Setting) -> Bool {
        switches[setting] ?? (Self.sizeCode(dynamicTypeSize) != nil)
    }
}
