//
//  CameraPill.swift
//  BelloHub
//

import SwiftUI

/// A short line over the camera's picture. It grows with the text size and wraps between words; the dark wash behind it
/// keeps the words readable on any picture (`CameraPalette`).
struct CameraPill: View {
    let text: Text
    var icon: Icon?
    var isWarning = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            if let icon {
                Image(icon: icon).font(Typography.footnoteStrong).accessibilityHidden(true)
            }
            text
                .font(Typography.footnoteStrong)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(isWarning ? CameraPalette.yellow : CameraPalette.label)
        .padding(.horizontal, Spacing.row)
        .padding(.vertical, Spacing.sm)
        .cameraControlSurface(
            RoundedRectangle(cornerRadius: Radius.tileSmall, style: .continuous),
            fill: isWarning ? CameraPalette.warning : CameraPalette.control
        )
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading) {
        CameraPill(text: Text(verbatim: "Foto anterior: 30 de nov."))
        CameraPill(text: Text(verbatim: "Mesma luz e zoom da foto de antes"), icon: .lock)
        CameraPill(text: Text(verbatim: "Pouca luz: chegue perto da janela"), icon: .alert, isWarning: true)
    }
    .padding()
    .background(CameraPalette.surround)
}
#endif
