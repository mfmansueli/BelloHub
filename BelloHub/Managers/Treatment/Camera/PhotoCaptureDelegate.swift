//
//  PhotoCaptureDelegate.swift
//  BelloHub
//

import AVFoundation

/// Collects one photo's bytes and hands them back. It is retained by the handle until the callback arrives.
/// `@unchecked Sendable`: it holds one immutable closure.
final class PhotoCaptureDelegate: NSObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    private let completion: @Sendable (Result<Data, Error>) -> Void

    init(completion: @escaping @Sendable (Result<Data, Error>) -> Void) {
        self.completion = completion
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let data = photo.fileDataRepresentation(), error == nil {
            completion(.success(data))
        } else {
            completion(.failure(CameraCaptureError.failed))
        }
    }
}
