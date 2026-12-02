//
//  ShutterButton.swift
//  BelloHub
//

import SwiftUI

/// The round shutter everybody knows: a white ring with the brand orange inside. While it waits for a steady hand or
/// for the photo, the disc shows a spinner and takes no second tap. Custom because the system has no shutter button.
struct ShutterButton: View {
    let label: Text
    var isBusy = false
    let action: () -> Void

    /// The ring's outer size; the same at every text size.
    static let size: CGFloat = 80
    private static let ringWidth: CGFloat = 4

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button {
            guard !isBusy else { return }
            action()
        } label: {
            Circle()
                .fill(Palette.action)
                .opacity(isEnabled ? 1 : 0.4)
                .overlay {
                    if isBusy { ProgressView().tint(Palette.onAction) }
                }
                .padding(Self.ringWidth * 2)
                .overlay { Circle().strokeBorder(CameraPalette.ring, lineWidth: Self.ringWidth) }
                .frame(width: Self.size, height: Self.size)
                .contentShape(Circle())
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityLabel(label)
        .accessibilityShowsLargeContentViewer {
            Label { label } icon: { Image(icon: .camera) }
        }
    }
}

#if DEBUG
#Preview {
    HStack {
        ShutterButton(label: Text(verbatim: "Take photo")) {}
        ShutterButton(label: Text(verbatim: "Take photo"), isBusy: true) {}
    }
    .padding()
    .background(CameraPalette.surround)
}
#endif
