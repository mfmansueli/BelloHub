//
//  FaceHiding.swift
//  BelloHub
//

import Foundation

/// What the post hides of the person (D143l). Optional: `none` is the default and nothing asks for another.
enum FaceHiding: String, CaseIterable, Identifiable, Sendable {
    case none
    /// A blurred band over the eyes; the skin stays visible.
    case eyes
    case face
    /// Wherever she draws.
    case brush

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .none: "photoPost.hide.none"
        case .eyes: "photoPost.hide.eyes"
        case .face: "photoPost.hide.face"
        case .brush: "photoPost.hide.brush"
        }
    }

    /// Whether the choice needs the iPhone to find the face first.
    var needsFace: Bool { self == .eyes || self == .face }
}
