//
//  View+CameraControlSurface.swift
//  BelloHub
//

import SwiftUI

private struct CameraControlSurface<Surface: InsettableShape>: ViewModifier {
    let shape: Surface
    let fill: Color
    @Environment(\.reducesTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        if reduceTransparency {
            content.background(CameraPalette.surround, in: shape)
        } else {
            // The measured wash is drawn over the glass, not mixed into its tint: what the system makes of a tint
            // depends on the picture behind it and cannot be measured.
            content.background(fill, in: shape).glassEffect(.clear, in: shape)
        }
    }
}

extension View {
    /// The surface of a control or a label over the camera's picture: Liquid Glass under the dark wash of
    /// `CameraPalette`; solid with Reduce Transparency.
    func cameraControlSurface(
        _ shape: some InsettableShape, fill: Color = CameraPalette.control
    ) -> some View {
        modifier(CameraControlSurface(shape: shape, fill: fill))
    }
}
