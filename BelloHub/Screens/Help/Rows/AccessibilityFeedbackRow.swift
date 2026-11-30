//
//  AccessibilityFeedbackRow.swift
//  BelloHub
//

import SwiftUI

/// Help's "Report an accessibility problem" row (accessibility excellence plan §2.9, wave 5 AX-S): it reads the
/// accessibility settings in use from the environment at the moment she taps it and hands the pre-filled body to
/// `onSend`. Its own view so HelpView does not carry a dozen environment values it never shows.
struct AccessibilityFeedbackRow: View {
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControl
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @Environment(\.accessibilityInvertColors) private var invertColors
    @Environment(\.accessibilityShowButtonShapes) private var buttonShapes
    @Environment(\.accessibilityDimFlashingLights) private var dimFlashingLights
    @Environment(\.colorScheme) private var colorScheme

    /// Receives the subject and the body; the caller opens Mail (and its no-mail fallback).
    let onSend: (_ subject: String, _ body: String) -> Void

    private var snapshot: AccessibilitySettingsSnapshot {
        AccessibilitySettingsSnapshot(
            voiceOver: voiceOver, switchControl: switchControl, dynamicTypeSize: dynamicTypeSize,
            boldText: legibilityWeight == .bold, increaseContrast: contrast == .increased, reduceMotion: reduceMotion,
            reduceTransparency: reduceTransparency,
            differentiateWithoutColor: differentiateWithoutColor, invertColors: invertColors,
            buttonShapes: buttonShapes, dimFlashingLights: dimFlashingLights, darkMode: colorScheme == .dark
        )
    }

    var body: some View {
        Button {
            let subject = String(interface: LocalizedStringResource("help.mail.accessibilitySubject"))
            let body = AccessibilityFeedbackMail.body(
                settings: snapshot, device: .current, language: InterfaceLocale.current.identifier
            )
            onSend(subject, body)
        } label: {
            SettingsRow(icon: .accessibility, tint: .peach, title: Text("help.accessibility"),
                    subtitle: Text("help.accessibility.subtitle"), showsChevron: true)
        }
        .accessibilityIdentifier("help.accessibilityButton")
    }
}

#Preview {
    AccessibilityFeedbackRow { _, _ in }
}
