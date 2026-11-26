//
//  CameraPreview.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// Hosts the live preview a `CameraCapturing` provides. UIKit only here, because SwiftUI has no preview layer of its
/// own. Smart Invert leaves the live picture alone, as it does the photos it takes (`DataImage`).
struct CameraPreview: UIViewRepresentable {
    let camera: any CameraCapturing

    func makeUIView(context: Context) -> UIView {
        let view = camera.makePreviewView()
        view.accessibilityIgnoresInvertColors = true
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}
