//
//  PatchTestChoice.swift
//  BelloHub
//

import Foundation

/// What the Result control of the patch test sheet offers (D188 H2.6): "See later" first, since the result comes 24 to
/// 72 hours after the test, then the three results. None is chosen for her (CLI-05).
enum PatchTestChoice: String, CaseIterable, Identifiable, Sendable {
    case later
    case noReaction
    case mildReaction
    case reaction

    var id: String { rawValue }

    /// The result it notes; nil for "See later".
    var result: PatchTestResult? {
        switch self {
        case .later: nil
        case .noReaction: .noReaction
        case .mildReaction: .mildReaction
        case .reaction: .reaction
        }
    }

    init(_ result: PatchTestResult) {
        switch result {
        case .noReaction: self = .noReaction
        case .mildReaction: self = .mildReaction
        case .reaction: self = .reaction
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .later: "health.patch.result.later"
        case .noReaction: "health.patch.result.none"
        case .mildReaction: "health.patch.result.mild"
        case .reaction: "health.patch.result.reaction"
        }
    }
}
