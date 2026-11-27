//
//  ToastProbe.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// A real `ToastService` with hand-moved time and a recording announcer, for the view models that raise toasts: a
/// test reads the pill on screen (`current`) and what VoiceOver heard (`lines`).
@MainActor
final class ToastProbe {
    let service: ToastService
    let scheduler = ManualToastScheduler()
    let announcer = RecordingAnnouncer()

    init() {
        let announcer = announcer
        service = ToastService(scheduler: scheduler, announcer: { announcer.announce($0) }, context: { .init() })
    }

    var current: Toast? { service.current }
    var lines: [String] { announcer.lines }

    /// The last thing VoiceOver heard, a pill's words or an announcement.
    var lastLine: String? { announcer.lines.last }

    /// Taps the toast's button.
    func tapAction() {
        service.performAction()
    }
}
