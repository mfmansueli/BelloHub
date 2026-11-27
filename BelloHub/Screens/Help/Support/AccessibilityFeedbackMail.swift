//
//  AccessibilityFeedbackMail.swift
//  BelloHub
//

import SwiftUI

/// The e-mail Help's "Report an accessibility problem" row opens (accessibility excellence plan §2.9): a question for
/// her to answer, then the app version, the iPhone, the language and the accessibility settings in use, so support can
/// reproduce the barrier. She sees the whole draft in Mail and can change or delete any line before sending; nothing
/// is sent by the app. The setting names are iOS's own in her language, joined by the locale's list format.
enum AccessibilityFeedbackMail {
    /// The body in the interface language. `language` is the interface language's identifier ("pt-BR").
    static func body(settings: AccessibilitySettingsSnapshot, device: DeviceFacts, language: String) -> String {
        let names = settings.settingsInUse.map { name(of: $0, size: settings.dynamicTypeSize) }
        let list = names.formatted(.list(type: .and).locale(InterfaceLocale.current))
        let settingsLine = names.isEmpty
            ? String(interface: LocalizedStringResource("help.accessibilityMail.noSettings"))
            : String(interface: LocalizedStringResource(
                "help.accessibilityMail.settings",
                defaultValue: "Accessibility settings on: \(list)"
            ))
        return [
            String(interface: LocalizedStringResource("help.accessibilityMail.prompt")),
            "",
            "",
            "",
            String(interface: LocalizedStringResource("help.accessibilityMail.details")),
            String(interface: LocalizedStringResource(
                "help.accessibilityMail.app", defaultValue: "App: \(device.appVersion)"
            )),
            String(interface: LocalizedStringResource(
                "help.accessibilityMail.device", defaultValue: "Device: \(device.model), iOS \(device.systemVersion)"
            )),
            String(interface: LocalizedStringResource(
                "help.accessibilityMail.language", defaultValue: "Language: \(language)"
            )),
            settingsLine
        ].joined(separator: "\n")
    }

    /// iOS's name of one setting; Larger Text carries the size code ("Larger Text (AX3)").
    static func name(of setting: AccessibilitySettingsSnapshot.Setting, size: DynamicTypeSize) -> String {
        guard let resource = names[setting] else {
            let code = AccessibilitySettingsSnapshot.sizeCode(size) ?? ""
            return String(interface: LocalizedStringResource(
                "help.accessibilityMail.setting.largerText", defaultValue: "Larger Text (\(code))"
            ))
        }
        return String(interface: resource)
    }

    /// Literal keys, so the catalog checks see each one; Larger Text is built above because it carries the size.
    private static let names: [AccessibilitySettingsSnapshot.Setting: LocalizedStringResource] = [
        .voiceOver: LocalizedStringResource("help.accessibilityMail.setting.voiceOver"),
        .switchControl: LocalizedStringResource("help.accessibilityMail.setting.switchControl"),
        .boldText: LocalizedStringResource("help.accessibilityMail.setting.boldText"),
        .increaseContrast: LocalizedStringResource("help.accessibilityMail.setting.increaseContrast"),
        .reduceMotion: LocalizedStringResource("help.accessibilityMail.setting.reduceMotion"),
        .reduceTransparency: LocalizedStringResource("help.accessibilityMail.setting.reduceTransparency"),
        .differentiateWithoutColor: LocalizedStringResource("help.accessibilityMail.setting.differentiateWithoutColor"),
        .invertColors: LocalizedStringResource("help.accessibilityMail.setting.invertColors"),
        .buttonShapes: LocalizedStringResource("help.accessibilityMail.setting.buttonShapes"),
        .dimFlashingLights: LocalizedStringResource("help.accessibilityMail.setting.dimFlashingLights"),
        .darkMode: LocalizedStringResource("help.accessibilityMail.setting.darkMode")
    ]
}
