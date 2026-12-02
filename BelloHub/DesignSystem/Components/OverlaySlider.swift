//
//  OverlaySlider.swift
//  BelloHub
//

import SwiftUI

/// The native slider on a capsule over a picture, between the icons of its two ends. The icons keep their size.
struct OverlaySlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let label: Text
    /// What VoiceOver reads as the value.
    let spokenValue: String
    let identifier: String

    /// Wide enough to set by hand, narrow enough to leave the corner free on a 375 pt iPhone.
    private static let maxWidth: CGFloat = 214

    var body: some View {
        HStack(spacing: Spacing.sm) {
            end(.faint)
            Slider(value: $value, in: range) { label }
                .tint(CameraPalette.label)
                .frame(minHeight: Spacing.gloveTarget)
                .contentShape(Rectangle())
                .accessibilityValue(Text(verbatim: spokenValue))
                .accessibilityIdentifier(identifier)
            end(.strong)
        }
        .padding(.horizontal, Spacing.row)
        .frame(height: Spacing.touchTarget)
        .cameraControlSurface(Capsule())
        .frame(maxWidth: Self.maxWidth, minHeight: Spacing.gloveTarget)
    }

    private func end(_ icon: Icon) -> some View {
        Image(icon: icon)
            .iconFont(14)
            .dynamicTypeSize(.large)
            .foregroundStyle(CameraPalette.label)
            .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var value = 0.35
    OverlaySlider(value: $value, range: 0.15...0.6, label: Text(verbatim: "How visible"), spokenValue: "35 %",
                  identifier: "preview.slider")
        .padding()
        .background(CameraPalette.surround)
}
#endif
