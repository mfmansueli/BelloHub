//
//  ScriptedFaceRegionDetector.swift
//  BelloHub
//

#if DEBUG
import CoreGraphics

/// `-uiFaces found`: the same face in every photo; `-uiFaces none`: no face. DEBUG only; it never ships.
struct ScriptedFaceRegionDetector: FaceRegionDetecting {
    enum Answer: String {
        case found
        case none
    }

    let answer: Answer

    func faces(in photo: CGImage) async throws -> [FaceRegion] {
        guard answer == .found else { return [] }
        let aspect = CGFloat(photo.height) / CGFloat(photo.width)
        return [FaceRegion(
            face: TurnedBox(
                center: CGPoint(x: 0.5, y: aspect * 0.45), size: CGSize(width: 0.6, height: 0.8), angle: 0
            ),
            eyes: TurnedBox(
                center: CGPoint(x: 0.5, y: aspect * 0.4), size: CGSize(width: 0.5, height: 0.16), angle: 0
            )
        )]
    }
}
#endif
