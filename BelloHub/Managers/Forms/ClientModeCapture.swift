//
//  ClientModeCapture.swift
//  BelloHub
//

import UIKit

/// The camera client mode uses for the selfie (F9e-selfie), the photos a form asks for (F9c) and a photo of a paper
/// (F9d): the system camera (`CameraPhotoPicker`, the client photo flow's), front for the selfie. A simulator has no
/// camera, so UI tests launched with `-uiCamera scripted` (DEBUG) get a generated picture at once instead.
enum ClientModeCapture {
    /// Whether a photo can be taken: the camera, or the scripted picture of a UI test.
    @MainActor
    static var isAvailable: Bool { isScripted || CameraPhotoPicker.isAvailable }

    @MainActor
    static var isScripted: Bool {
        #if DEBUG
        LaunchOptions.current.uiCamera == "scripted"
        #else
        false
        #endif
    }

    #if DEBUG
    /// A plain picture, as the scripted camera of the treatment flow takes one. Fictional, DEBUG only.
    static func scriptedPhoto() -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: 480, height: 640)
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.8) { context in
            UIColor(red: 0.93, green: 0.82, blue: 0.78, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.80, green: 0.62, blue: 0.55, alpha: 1).setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 120, y: 160, width: 240, height: 300))
        }
    }
    #endif
}
