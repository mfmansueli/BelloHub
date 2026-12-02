//
//  View+CameraShutterButtons.swift
//  BelloHub
//

import AVKit
import SwiftUI

extension View {
    /// The volume buttons (and Camera Control) take the photo, so both hands hold the iPhone still (D143g). SwiftUI's
    /// form of `AVCaptureEventInteraction`; the system sends the presses only while a capture session runs, so the
    /// volume works as always everywhere else.
    func cameraShutterButtons(isEnabled: Bool, action: @escaping () -> Void) -> some View {
        onCameraCaptureEvent(isEnabled: isEnabled) { event in
            if event.phase == .ended { action() }
        }
    }
}
