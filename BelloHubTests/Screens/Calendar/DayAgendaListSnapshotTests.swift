//
//  DayAgendaListSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The day as one line of time (D166) in every snapshot cell (`ComponentSnapshot`): a visit to confirm with something
/// to remember, a confirmed one with no chip, a break, a blocked time with its reason, and free time.
@MainActor
@Suite("DayAgendaList snapshots")
struct DayAgendaListSnapshotTests {
    @Test("The list of the day fits in every language, theme, text size and width")
    func sweep() async {
        let blockID = UUID()
        let booked = Self.visit(hour: 9, status: .booked)
        let confirmed = Self.visit(hour: 11, status: .confirmed)
        await ComponentSnapshot("DayAgendaList")
            .state("visits, a break, a block and free time") { context in
                DayAgendaList(
                    layout: Self.layout(blockID: blockID), appointments: [booked, confirmed],
                    blocks: [TimeBlock(
                        id: blockID, startsAt: Self.time(14), endsAt: Self.time(15), reason: "Training"
                    )],
                    freeWindows: [FreeWindow(
                        interval: DateInterval(start: Self.time(16), end: Self.time(18)), starts: [Self.time(16)]
                    )],
                    clientName: { $0.id == booked.id ? "Maria Aparecida dos Santos" : "Ana" },
                    reminder: { $0.id == booked.id ? "Ask about the new shade" : nil },
                    formatters: context.formatters, onBook: { _ in }, onReschedule: { _ in }, onCancel: { _ in },
                    onEditBlock: { _ in }
                )
            }
            .sweep()
    }

    private static func time(_ hour: Int) -> Date {
        TestClock.date("2026-09-30 \(hour < 10 ? "0" : "")\(hour):00", zone: "Europe/Berlin")
    }

    private static func visit(hour: Int, status: AppointmentStatus) -> Appointment {
        Appointment(
            clientID: UUID(), serviceName: "Glow Facial", startsAt: time(hour), endsAt: time(hour + 1),
            totalMinutes: 60, status: status, createdAt: TestClock.now
        )
    }

    private static func layout(blockID: UUID) -> CalendarDayLayout {
        CalendarDayLayout(
            day: time(9), window: DateInterval(start: time(8), end: time(19)), hourMarks: [], visits: [],
            bands: [
                .init(interval: DateInterval(start: time(12), end: time(13)), kind: .breakTime(label: "Lunch")),
                .init(interval: DateInterval(start: time(14), end: time(15)), kind: .blocked(id: blockID))
            ],
            workingWindows: [], isClosed: false, dayOff: nil
        )
    }
}
