//
//  SettingsToastProbe.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// A real `ToastService` with hand-moved timers and a recording announcer, for the settings view model tests: a test
/// reads `current` for the kind, the words and the button, and runs the button with `tapAction()`.
@MainActor
final class SettingsToastProbe {
    let scheduler = ManualToastScheduler()
    let announcer = RecordingAnnouncer()
    private(set) lazy var service = ToastService(
        scheduler: scheduler, announcer: { [announcer] in announcer.announce($0) },
        context: { ToastTiming.Context() }
    )

    var current: Toast? { service.current }
    var message: String? { service.current?.message }
    var kind: ToastKind? { service.current?.kind }
    var actionTitle: ToastAction.Title? { service.current?.action?.title }
    /// What VoiceOver heard, pills and announcements alike.
    var spoken: [String] { announcer.lines }

    /// Taps the toast's button (Undo, Try again): the toast goes and the closure runs.
    func tapAction() {
        service.performAction()
    }
}
