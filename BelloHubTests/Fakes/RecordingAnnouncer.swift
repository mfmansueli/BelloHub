//
//  RecordingAnnouncer.swift
//  BelloHubTests
//

import Foundation

/// Keeps what would have been said to VoiceOver, in order.
@MainActor
final class RecordingAnnouncer {
    private(set) var lines: [String] = []

    func announce(_ line: String) {
        lines.append(line)
    }
}
