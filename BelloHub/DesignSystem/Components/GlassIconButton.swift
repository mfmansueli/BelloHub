//
//  GlassIconButton.swift
//  BelloHub
//

import SwiftUI

/// A round icon button over a picture (the camera): drawn at 44 pt and answering in the glove size (56 pt). The icon
/// keeps its size at every text size, so it never covers the picture, and shows its name large on a long press (the
/// system's Large Content Viewer, D143i). On, it turns light and VoiceOver says "selected".
///
/// Custom because the system's glass button takes its look from what is behind it, which over a photo cannot be
/// measured (`View+CameraControlSurface`).
struct GlassIconButton: View {
    let icon: Icon
    let label: Text
    var isOn = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(icon: icon)
                .iconFont(20, weight: .medium)
                .dynamicTypeSize(.large)
                .foregroundStyle(isOn ? CameraPalette.onControlOn : CameraPalette.label)
                .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                .cameraControlSurface(Circle(), fill: isOn ? CameraPalette.controlOn : CameraPalette.control)
                .frame(width: Spacing.gloveTarget, height: Spacing.gloveTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityLabel(label)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityShowsLargeContentViewer {
            Label { label } icon: { Image(icon: icon) }
        }
    }
}

#if DEBUG
#Preview {
    HStack {
        GlassIconButton(icon: .overlay, label: Text(verbatim: "Off")) {}
        GlassIconButton(icon: .overlay, label: Text(verbatim: "On"), isOn: true) {}
    }
    .padding()
    .background(CameraPalette.surround)
}
#endif
