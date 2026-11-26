//
//  DocumentScannerSheet.swift
//  BelloHub
//

import SwiftUI
import VisionKit

/// The system document camera for SwiftUI (UIKit only through a representable, CLAUDE.md section 1). It finds the
/// page's edges and straightens it; the pages it returns are handed back as JPEG images and never saved anywhere else.
struct DocumentScannerSheet: UIViewControllerRepresentable {
    /// The scanned pages, or nil when she canceled or the scanner failed.
    let onFinish: ([Data]?) -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = context.coordinator
        return scanner
    }

    func updateUIViewController(_ scanner: VNDocumentCameraViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onFinish: onFinish)
    }

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        private let onFinish: ([Data]?) -> Void

        init(onFinish: @escaping ([Data]?) -> Void) {
            self.onFinish = onFinish
        }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan
        ) {
            let pages = (0..<scan.pageCount).compactMap { scan.imageOfPage(at: $0).jpegData(compressionQuality: 0.85) }
            onFinish(pages)
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            onFinish(nil)
        }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController, didFailWithError error: any Error
        ) {
            onFinish(nil)
        }
    }
}
