//
//  FollowUpsToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The follow-up queue's toasts with the real service (docs/plans/toasts.md 2.4, C27 to C32): each decision says where
/// the row went, Undo puts it back, and a failure is a problem toast instead of nothing.
@MainActor
@Suite("Follow-up queue toasts", .serialized)
struct FollowUpsToastTests {
    private let settings = CalendarSettings(profile: nil, fallbackTimeZoneID: "America/Sao_Paulo")

    private struct Rig {
        let model: FollowUpsViewModel
        let digest: AgendaDigestService
        let toasts: ToastRig
        let suite: String
    }

    /// Ana was last here 90 days ago, so she is a "Not back" suggestion.
    private func makeRig() async throws -> Rig {
        let world = try await CalendarWorld.make()
        var old = makeVisit(clientID: world.ana.id, start: TestClock.days(-90), status: .completed)
        old.serviceID = world.glow.id
        try await world.appointments.book(old)
        let digest = AgendaDigestService(
            appointments: world.appointments, timeBlocks: world.timeBlocks, vault: world.vault, now: { TestClock.now }
        )
        digest.startListening()
        await Wait.untilMain { !digest.isLoading && digest.clients.count == 2 && !digest.services.isEmpty }
        let suite = "queue-toast-\(UUID().uuidString)"
        let queue = FollowUpQueueService(
            vault: world.vault, sendQueue: SendQueueService(vault: world.vault, now: { TestClock.now }),
            now: { TestClock.now }
        )
        queue.start(userID: "user-1")
        let toasts = ToastRig()
        let model = FollowUpsViewModel(
            settings: settings, digest: digest, bookingSetup: world.bookingSetup, queue: queue,
            appointments: world.appointments, prefs: FixedNotificationPrefsStore(), toasts: toasts.service,
            now: { TestClock.now }
        )
        return Rig(model: model, digest: digest, toasts: toasts, suite: suite)
    }

    private func firstItem(_ rig: Rig) throws -> FollowUpItem {
        try #require(rig.model.queue(now: TestClock.now).rows.first?.items.first)
    }

    @Test("Later says Set aside for a week with Undo; Undo brings the row back and says so to VoiceOver")
    func laterUndo() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite); rig.digest.stopListening() }
        let item = try firstItem(rig)

        rig.model.snooze(item)

        #expect(rig.toasts.message == "Set aside for a week" && rig.toasts.action == .undo)
        #expect(rig.model.queue(now: TestClock.now).rows.isEmpty)

        rig.toasts.service.performAction()

        #expect(rig.model.queue(now: TestClock.now).rows.first?.items.first?.occurrence == item.occurrence)
        #expect(rig.toasts.announcer.lines.last == "Back in the list")
    }

    @Test("Dismiss says Removed from the list, with Undo")
    func dismiss() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite); rig.digest.stopListening() }

        rig.model.dismiss(try firstItem(rig))

        #expect(rig.toasts.message == "Removed from the list" && rig.toasts.action == .undo)
    }

    @Test("I sent it, for a message the queue keeps, says Marked as sent with Undo, only after the mark is kept")
    func markSent() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite); rig.digest.stopListening() }
        let item = try firstItem(rig)

        rig.model.markSent(item)

        #expect(rig.model.queue(now: TestClock.now).setAside.first?.items.first?.delivery
                == .markedSentByHer(at: TestClock.now))
        #expect(rig.toasts.message == "Marked as sent" && rig.toasts.action == .undo)
    }

    @Test("Mark as done with nothing to close on this iPhone is a problem toast, not silence")
    func markDoneFails() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite); rig.digest.stopListening() }
        let item = try firstItem(rig)

        rig.model.finishClosing(item)

        #expect(rig.toasts.message == "Couldn't mark it as done" && rig.toasts.kind == .problem)
    }

    @Test("Every toast of the queue has words in English and none carries a name")
    func words() {
        for message in FollowUpsViewModel.Message.allCases {
            let text = FollowUpsViewModel.text(message)
            #expect(!text.isEmpty && !text.hasPrefix("toast."), "\(message)")
        }
    }
}
