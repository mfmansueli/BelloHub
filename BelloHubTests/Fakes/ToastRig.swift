//
//  ToastRig.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// A real `ToastService` with a recording announcer and a hand-moved clock, for the view models that raise toasts
/// (TS-04 and the other toast slices): a test reads the pill and what VoiceOver heard, and nothing waits on a timer.
@MainActor
struct ToastRig {
    let service: ToastService
    let announcer: RecordingAnnouncer
    let scheduler: ManualToastScheduler

    init() {
        let announcer = RecordingAnnouncer()
        let scheduler = ManualToastScheduler()
        self.announcer = announcer
        self.scheduler = scheduler
        service = ToastService(
            scheduler: scheduler, announcer: { announcer.announce($0) }, context: { ToastTiming.Context() }
        )
    }

    /// The pill on screen, or nil.
    var current: Toast? { service.current }
}
