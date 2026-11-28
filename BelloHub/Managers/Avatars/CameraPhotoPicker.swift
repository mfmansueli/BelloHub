//
//  CameraPhotoPicker.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The system camera for an avatar photo (UIKit only through a representable, CLAUDE.md section 1). The photo comes
/// back as JPEG bytes, whole: the app's Move and scale step (`AvatarFramingView`, PHOTO-2) frames it next, as it frames
/// a photo from the library, so the system's own square editing (`allowsEditing`) is off and the step is not done
/// twice. It is never written to the camera roll or a file (docs/05, "Photos pipeline"). The treatment flow keeps its
/// own in-app camera: this one is the familiar Contacts-style capture, which fits a portrait.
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
        picker.allowsEditing = false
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
            let image = info[.originalImage] as? UIImage
            onFinish(image?.jpegData(compressionQuality: 0.9))
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onFinish(nil)
        }
    }
}
