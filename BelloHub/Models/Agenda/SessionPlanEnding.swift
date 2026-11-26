//
//  SessionPlanEnding.swift
//  BelloHub
//

import Foundation

/// How a plan ended: she says so herself. "Finished" is her word for a series that is over, never a verdict about the
/// result; "Stopped" is a series left before its last session. Either can be undone (`SessionPlan.ending = nil`).
enum SessionPlanEnding: String, Codable, CaseIterable, Identifiable, Sendable {
    case finished
    case stopped

    var id: String { rawValue }

    /// A value a newer version wrote reads as stopped: the plan is over either way, and nothing reminds her of it.
    init(from decoder: any Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = SessionPlanEnding(rawValue: raw) ?? .stopped
    }

    var title: LocalizedStringResource {
        switch self {
        case .finished: LocalizedStringResource("sessionPlan.ending.finished", defaultValue: "Finished")
        case .stopped: LocalizedStringResource("sessionPlan.ending.stopped", defaultValue: "Stopped")
        }
    }
}
