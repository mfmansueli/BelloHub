//
//  CameraPhotoPicker.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The system camera for an avatar photo (UIKit only through a representable, CLAUDE.md section 1), with the system's
/// square crop. The photo comes back as JPEG bytes and goes straight to `AvatarPhotoService`; it is never written to
/// the camera roll or a file (docs/05, "Photos pipeline"). The treatment flow keeps its own in-app camera: this one is
/// the familiar Contacts-style capture, which fits a portrait and needs no screen of ours.
struct CameraPhotoPicker: UIViewControllerRepresentable {
    /// Her own photo opens on the front camera; a client's on the back one.
    var prefersFrontCamera = false
    /// The photo, or nil when she canceled.
    let onFinish: (Data?) -> Void

    /// False on an iPhone whose camera is restricted, and on the simulator.
    static var isAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.allowsEditing = true
        if prefersFrontCamera, UIImagePickerController.isCameraDeviceAvailable(.front) {
            picker.cameraDevice = .front
        }
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ picker: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onFinish: onFinish)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        private let onFinish: (Data?) -> Void

        init(onFinish: @escaping (Data?) -> Void) {
            self.onFinish = onFinish
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            let image = (info[.editedImage] ?? info[.originalImage]) as? UIImage
            onFinish(image?.jpegData(compressionQuality: 0.9))
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onFinish(nil)
        }
    }
}
