//
//  FaceRegionDetector.swift
//  BelloHub
//

import CoreGraphics
import Vision

/// The default search: Vision's face landmarks, on the iPhone and off the main actor.
struct FaceRegionDetector: FaceRegionDetecting {
    func faces(in photo: CGImage) async throws -> [FaceRegion] {
        try await Task.detached(priority: .userInitiated) {
            let request = VNDetectFaceLandmarksRequest()
            try VNImageRequestHandler(cgImage: photo).perform([request])
            let size = CGSize(width: photo.width, height: photo.height)
            return (request.results ?? []).map { face in
                FaceRegionMapping.region(
                    box: face.boundingBox,
                    leftEye: face.landmarks?.leftEye?.pointsInImage(imageSize: size) ?? [],
                    rightEye: face.landmarks?.rightEye?.pointsInImage(imageSize: size) ?? [],
                    imageSize: size
                )
            }
        }.value
    }
}
