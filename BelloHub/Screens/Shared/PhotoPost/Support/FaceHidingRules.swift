//
//  FaceHidingRules.swift
//  BelloHub
//

import Foundation

/// What each choice of "Hide face" blurs in one photo, and what to tell her about the search. Pure.
enum FaceHidingRules {
    enum Notice: Equatable {
        /// No photo has a face the iPhone could find.
        case notFound
        /// Some have one and some do not: those stay as they are.
        case someNotFound
    }

    static func areas(
        for hiding: FaceHiding, faces: [FaceRegion], strokes: [BrushStroke]
    ) -> [HiddenArea] {
        switch hiding {
        case .none: []
        case .eyes: faces.map { .band($0.eyes) }
        case .face: faces.map { .oval($0.face) }
        case .brush: strokes.map { .stroke($0) }
        }
    }

    /// `faceCounts`: one per photo the post shows.
    static func notice(for hiding: FaceHiding, faceCounts: [Int]) -> Notice? {
        guard hiding.needsFace, faceCounts.contains(0) else { return nil }
        return faceCounts.allSatisfy { $0 == 0 } ? .notFound : .someNotFound
    }
}
