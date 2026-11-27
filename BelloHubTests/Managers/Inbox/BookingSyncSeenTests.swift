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
