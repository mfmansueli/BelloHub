//
//  ToggleRow.swift
//  BelloHub
//

import SwiftUI

/// A row with a title, an optional line under it and the system switch. The switch is the native one, tinted sage,
/// so VoiceOver, Switch Control and Dynamic Type all behave as in Settings.
struct ToggleRow: View {
    let title: String
    let subtitle: Text?
    @Binding var isOn: Bool
    let identifier: String?

    init(title: String, subtitle: String? = nil, isOn: Binding<Bool>, identifier: String? = nil) {
        self.init(title: title, subtitle: subtitle.map { Text(verbatim: $0) }, isOn: isOn, identifier: identifier)
    }

    /// For a line whose spoken form differs from what it shows (a screen's `Text(spoken:locale:)`, which reads an
    /// argument without its bidi isolates).
    init(title: String, subtitle: Text?, isOn: Binding<Bool>, identifier: String? = nil) {
        self.title = title
        self.subtitle = subtitle
        _isOn = isOn
        self.identifier = identifier
    }

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: title)
                    .font(isOn ? Typography.bodyStrong : Typography.body)
                    .foregroundStyle(Palette.ink)
                if let subtitle {
                    subtitle.font(Typography.meta).foregroundStyle(Palette.ink2)
                }
            }
        }
        .tint(Palette.sage)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 52)
        .accessibilityIdentifier(identifier ?? "")
    }
}
