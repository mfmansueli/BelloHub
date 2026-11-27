//
//  ToastRig.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// A real `ToastService` with a hand-moved clock and a recording announcer, for the view models that raise toasts
/// (docs/plans/toasts.md section 5: tests use the real service, never a fake). One rig for every toast slice (the
/// TS-03 and TS-04 copies were merged into this one).
@MainActor
struct ToastRig {
    let service: ToastService
    let scheduler: ManualToastScheduler
    let announcer: RecordingAnnouncer

    init() {
        let scheduler = ManualToastScheduler()
        let announcer = RecordingAnnouncer()
        self.scheduler = scheduler
        self.announcer = announcer
        service = ToastService(scheduler: scheduler, announcer: { announcer.announce($0) }, context: { .init() })
    }

    /// The pill on screen, or nil.
    var current: Toast? { service.current }

    /// The toast on screen: its words, kind and button.
    var message: String? { service.current?.message }
    var kind: ToastKind? { service.current?.kind }
    var action: ToastAction.Title? { service.current?.action?.title }
}
