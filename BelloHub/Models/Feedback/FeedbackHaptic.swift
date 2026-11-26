//
//  FeedbackHaptic.swift
//  BelloHub
//

import Foundation

/// The three haptics a result can play. A Foundation type so the result table (`FeedbackKind`) stays in Models;
/// the toast host turns it into SwiftUI's `SensoryFeedback` (`ToastFeedback`).
enum FeedbackHaptic: String, CaseIterable, Sendable {
    case success
    case warning
    case error
}
