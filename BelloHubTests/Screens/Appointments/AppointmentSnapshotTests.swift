//
//  AppointmentSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The appointment screen's parts (D127) in every snapshot cell (`ComponentSnapshot`): the visit's title block with
/// its chips and plan chip, Before you start (her note for today, the photo reminder, the checks with their steps), the
/// last visit with what she wrote, the reminder line, and the share fallback row, with long names and words.
@MainActor
@Suite("Appointment snapshots")
struct AppointmentSnapshotTests {
    private static let start = TestClock.now.addingTimeInterval(30 * 60)

    private static func makeVisit(home: Bool = false) -> Appointment {
        var visit = Appointment(
            clientID: UUID(), serviceName: "Limpeza de pele profunda com extração", startsAt: start,
            endsAt: start.addingTimeInterval(90 * 60), status: .confirmed, createdAt: TestClock.days(-3)
        )
        visit.atClientHome = home
        visit.lateByMinutes = 15
        return visit
    }

    private static func makePlan() -> PreVisitChecklist.Plan {
        PreVisitChecklist.Plan(
            planID: UUID(), name: "Skin barrier repair", intervalWeeks: 2,
            progress: SessionPlanProgress(totalSessions: 6, completedSessions: 2, bookedSessions: 1, steps: []),
            isThisVisitsPlan: true, thisVisitsSession: 3
        )
    }

    private static func makeChecklist(_ visit: Appointment) -> PreVisitChecklist {
        let service = Service(
            name: visit.serviceName, durationMinutes: 90, remindBeforeAfterPhotos: true, requiresPatchTest: true
        )
        return PreVisitChecklist.make(
            PreVisitChecklist.Input(client: makeClient(), appointment: visit, service: service), now: TestClock.now,
            calendar: TestClock.calendar()
        )
    }

    private static func makeLastVisit() -> VisitSummary? {
        let record = TreatmentRecord(
            clientID: UUID(), serviceName: "Glow Facial", createdAt: TestClock.days(-28),
            performedAt: TestClock.days(-28), result: .good, technique: "Light pressure around the eyes",
            productsUsed: ["Hyaluronic serum", "Calming mask"], resultDetail: "Even tone, less redness",
            reaction: "Mild redness for an hour"
        )
        return AppointmentRecords.make(
            appointmentID: UUID(), startsAt: start, records: [record], now: TestClock.now,
            list: { $0.joined(separator: ", ") }
        ).previousVisit
    }

    @Test("The visit's title block fits in every language, theme, text size and width")
    func titleBlock() async {
        await ComponentSnapshot("AppointmentTitleBlock")
            .state("home visit, late, plan") { context in
                AppointmentTitleBlock(
                    appointment: Self.makeVisit(home: true), clientID: UUID(), plan: Self.makePlan(),
                    formatters: context.formatters, now: TestClock.now
                )
            }
            .sweep()
    }

    @Test("Before you start fits in every language, theme, text size and width")
    func beforeYouStart() async {
        let visit = Self.makeVisit()
        await ComponentSnapshot("AppointmentBeforeYouStartSection")
            .state("note for today, photo reminder, checks with steps") { context in
                AppointmentBeforeYouStartSection(
                    checklist: Self.makeChecklist(visit), serviceName: visit.serviceName,
                    rememberToday: "Lighter pressure near the eyes; she prefers lukewarm water.",
                    showsPhotoReminder: true, formatters: context.formatters, now: TestClock.now,
                    onRecord: { _ in }, onSendHealthForm: {}, onOpenHealth: {}
                )
            }
            .sweep()
    }

    @Test("The last visit with what she wrote fits in every language, theme, text size and width")
    func lastVisit() async {
        await ComponentSnapshot("AppointmentLastVisitSection")
            .state("visit with details") { context in
                AppointmentLastVisitSection(
                    visit: Self.makeLastVisit(), lastBooking: nil, formatters: context.formatters, now: TestClock.now,
                    loadThumbnail: { _ in nil }, onOpen: { _ in }
                )
            }
            .sweep()
    }

    @Test("Edit appointment's add-a-guest row and change-time link fit in every language, theme, text size and width")
    func editRows() async {
        await ComponentSnapshot("EditAppointmentRows")
            .state("add a guest") { _ in AddRowLabel(title: "newAppointment.guests.add") }
            .state("change the time") { context in
                Button {} label: { Text(verbatim: context.string("appointmentEdit.changeTime")) }
                    .buttonStyle(.belloLink)
            }
            .sweep()
    }

    @Test("The reminder line and the share fallback row fit in every language, theme, text size and width")
    func lines() async {
        await ComponentSnapshot("AppointmentLines")
            .state("reminder waiting") { context in
                AppointmentReminderRow(
                    reminder: .waiting(.conversationOpened(at: TestClock.days(-2))), formatters: context.formatters,
                    onConfirmed: {}, onMarkSent: {}, onRemind: {}
                )
            }
            .state("share fallback") { _ in
                ShareFallbackCard(text: "See you tomorrow at 15:00.")
            }
            .sweep()
    }
}
