//
//  BookingSyncSeenTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("BookingSyncService seen marks")
struct BookingSyncSeenTests {
    @Test("I18: Mark all as seen empties the new changes, and its Undo puts back exactly what was new")
    func markAllSeenUndo() async {
        let moved = makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 2)
        let other = makeIncomingBooking(id: "bk-2", status: .cancelledByClient, daysAhead: 3)
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [moved, other]))
        await rig.start()
        defer { rig.cleanUp() }
        rig.sync.markSeen(bookingID: "bk-1")
        let newBefore = rig.sync.snapshot.unseenChanges.map(\.id)
        #expect(newBefore == ["bk-2"])

        let before = rig.sync.markAllSeen()
        #expect(rig.sync.snapshot.unseenChanges.isEmpty)

        rig.sync.restoreSeen(before)
        #expect(rig.sync.snapshot.unseenChanges.map(\.id) == newBefore, "what she had seen stays seen")
    }

    @Test("Alerts' Mark all as seen shows a done toast whose Undo brings the changes back")
    func alertsToastUndo() async throws {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [
            makeIncomingBooking(id: "bk-1", status: .cancelledByClient, daysAhead: 2)
        ]))
        await rig.start()
        defer { rig.cleanUp() }
        let count = rig.sync.snapshot.unseenChanges.count
        #expect(count == 1)
        let toasts = ToastRig()
        let model = makeAlerts(rig: rig, toasts: toasts.service)

        model.markAllActivitySeen()
        #expect(rig.sync.snapshot.unseenChanges.isEmpty)
        #expect(toasts.current?.message == "All marked as seen" && toasts.current?.kind == .done)
        #expect(toasts.current?.action?.title == .undo)

        toasts.service.performAction()
        #expect(rig.sync.snapshot.unseenChanges.count == count)
    }

    @Test("D124b: a sync asked for during a read returns after that pass and one more, so her own change is seen")
    func syncWaitsForRunningPass() async throws {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [
            makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 2)
        ]))
        await rig.start()
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)
        let gate = Gate()
        await rig.repository.holdBookingsRead(at: gate)
        let held = Task { await rig.sync.syncAsync() }
        #expect(await Wait.untilMain { gate.hasWaiter }, "a read that began before her change is in flight")

        try await rig.appointments.cancel(id: visit.id, by: .professional, policy: .standard, now: TestClock.now)
        #expect(await Wait.until { await rig.repository.writes.contains("cancelBookingByOwner:bk-1") })
        let asked = Flag()
        let second = Task {
            asked.isOn = true
            await rig.sync.syncAsync()
            return rig.sync.snapshot.booking(id: "bk-1")?.status
        }
        // The busy branch runs to its wait without a suspension, so once `asked` is on, the second call is waiting.
        #expect(await Wait.untilMain { asked.isOn })
        #expect(rig.sync.isSyncing, "the first pass is still held")

        gate.open()
        let status = await second.value
        await held.value

        #expect(status == .cancelledByPro, "it returned only after the extra pass read her change")
        #expect(await Wait.untilMain { rig.sync.snapshot.seenUpdates["bk-1"] != nil })
        #expect(!rig.sync.snapshot.unseenChanges.contains { $0.id == "bk-1" }, "her own cancel is no news")
    }

    @MainActor
    private final class Flag {
        var isOn = false
    }

    private func makeAlerts(rig: InboxRig, toasts: ToastService) -> AlertsViewModel {
        let vault = rig.vault
        let permissions = PermissionService(provider: FakePermissionStatusProvider(status: .granted))
        let notifications = NotificationService(
            appointments: rig.appointments, vault: vault, permissions: permissions,
            profile: ProfileService(vault: vault), prefs: FixedNotificationPrefsStore(),
            scheduler: FakeNotificationScheduler(), now: { TestClock.now }
        )
        return AlertsViewModel(
            settings: CalendarSettings(profile: nil, fallbackTimeZoneID: "America/Sao_Paulo"),
            digest: AgendaDigestService(
                appointments: rig.appointments, timeBlocks: TimeBlockService(vault: vault), vault: vault
            ),
            bookingSetup: BookingSetupService(vault: vault), permissions: permissions, notifications: notifications,
            prefs: FixedNotificationPrefsStore(), inbox: rig.sync, toasts: toasts
        )
    }
}
