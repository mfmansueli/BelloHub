//
//  CameraControlsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The icon-only controls of the camera draw no words, so `ComponentSnapshot` has nothing to check on them; their sizes
/// are what must hold: the same at every text size, and large enough for a gloved finger.
@MainActor
@Suite("Camera controls")
struct CameraControlsTests {
    private static let sizes: [DynamicTypeSize] = [.xSmall, .large, .xxxLarge, .accessibility3, .accessibility5]

    private func size(_ view: some View, at textSize: DynamicTypeSize) -> CGSize {
        let host = UIHostingController(rootView: view.environment(\.dynamicTypeSize, textSize))
        return host.sizeThatFits(in: CGSize(width: 400, height: 400))
    }

    @Test("The icon button answers in 56 pt and keeps its size at every text size")
    func iconButton() {
        for textSize in Self.sizes {
            let button = GlassIconButton(icon: .overlay, label: Text(verbatim: "Show"), isOn: true) {}
            #expect(size(button, at: textSize) == CGSize(width: 56, height: 56), "\(textSize)")
        }
    }

    @Test("The shutter is 80 pt at every text size, also while it works")
    func shutter() {
        for textSize in Self.sizes {
            for isBusy in [false, true] {
                let shutter = ShutterButton(label: Text(verbatim: "Take photo"), isBusy: isBusy) {}
                #expect(size(shutter, at: textSize) == CGSize(width: 80, height: 80), "\(textSize)")
            }
        }
    }

    @Test("The slider answers in 56 pt and leaves the corner free on the narrowest iPhone")
    func slider() {
        for textSize in Self.sizes {
            let slider = OverlaySlider(
                value: .constant(0.3), range: 0.15...0.6, label: Text(verbatim: "How visible"), spokenValue: "30 %",
                identifier: "test.slider"
            )
            let measured = size(slider, at: textSize)
            #expect(measured.height == 56, "\(textSize)")
            #expect(measured.width <= 375 - 2 * Spacing.sm - 2 * Spacing.gloveTarget - 2 * Spacing.xxs, "\(textSize)")
        }
    }
}
