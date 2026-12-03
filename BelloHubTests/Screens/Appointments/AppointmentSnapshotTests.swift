//
//  AppointmentSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The appointment screen's parts (D127) in every snapshot cell (`ComponentSnapshot`): the top card with its chips and
/// plan chip, Before you start (the photo reminder, the checks with their steps, a signed consent), the last visit
/// with what she wrote, the action rows, the reminder line, and the share fallback row, with long names and words.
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

    private static func makeChecklist(_ visit: Appointment, consents: [ConsentRecord] = []) -> PreVisitChecklist {
        let service = Service(
            name: visit.serviceName, durationMinutes: 90, remindBeforeAfterPhotos: true, requiresPatchTest: true
        )
        return PreVisitChecklist.make(
            PreVisitChecklist.Input(
                client: makeClient(), appointment: visit, service: service, consents: consents
            ),
            now: TestClock.now, calendar: TestClock.calendar()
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

    @Test("The visit's top card fits in every language, theme, text size and width")
    func topCard() async {
        await ComponentSnapshot("AppointmentTopCard")
            .state("home visit, late, plan") { context in
                Self.top(Self.makeVisit(home: true), plan: Self.makePlan(), context)
            }
            .state("first visit") { context in Self.top(Self.makeVisit(), isFirst: true, context) }
            .sweep()
    }

    private static func top(
        _ visit: Appointment, isFirst: Bool = false, plan: PreVisitChecklist.Plan? = nil, _ context: SnapshotContext
    ) -> some View {
        let client = makeClient(name: "Maria Aparecida dos Santos")
        return VStack(spacing: Spacing.row) {
            AppointmentTopCard(
                client: client, appointment: visit, isFirstVisit: isFirst, plan: plan, formatters: context.formatters,
                now: TestClock.now, onOpenClient: {}
            )
            AppointmentTopDetails(
                client: client, appointment: visit, isFirstVisit: isFirst, plan: plan, formatters: context.formatters,
                now: TestClock.now
            )
        }
        .environment(\.locale, context.locale)
    }

    @Test("The action rows fit in every language, theme, text size and width")
    func actions() async {
        let layouts = [
            AppointmentActionLayout(
                primary: .registerVisit, quick: [.complete, .message],
                secondary: [.runningLate, .reschedule, .noShow, .cancel]
            ),
            AppointmentActionLayout(primary: .bookAgain, quick: [.message], secondary: [.undoNoShow])
        ]
        await ComponentSnapshot("AppointmentActionsSection")
            .state("during the visit") { _ in
                AppointmentActionsSection(layout: layouts[0], isWorking: false, onAction: { _ in })
            }
            .state("after a no-show") { _ in
                AppointmentActionsSection(layout: layouts[1], isWorking: false, onAction: { _ in })
            }
            .state("health, consent missing") { _ in AppointmentHealthRow(isConsentMissing: true, onOpen: {}) }
            .sweep()
    }

    @Test("Before you start fits in every language, theme, text size and width")
    func beforeYouStart() async {
        let visit = Self.makeVisit()
        await ComponentSnapshot("AppointmentBeforeYouStartSection")
            .state("photo reminder, checks with steps") { context in
                AppointmentBeforeYouStartSection(
                    checklist: Self.makeChecklist(visit), serviceName: visit.serviceName,
                    showsPhotoReminder: true, formatters: context.formatters, now: TestClock.now,
                    onRecord: { _ in }, onSendHealthForm: {}, onOpenHealth: {}
                )
            }
            .state("a first visit: the form is offered above") { context in
                AppointmentBeforeYouStartSection(
                    checklist: Self.makeChecklist(visit, consents: [makeConsent()]), serviceName: visit.serviceName,
                    showsPhotoReminder: false, formatters: context.formatters, now: TestClock.now,
                    onRecord: { _ in }, onSendHealthForm: nil, showsHealthForm: false, onOpenHealth: {}
                )
            }
            .sweep()
    }

    @Test("What to read before a visit fits in every language, theme, text size and width")
    func beforeVisit() async {
        let visit = Self.makeLastVisit()
        let full = BeforeVisitSummary(
            important: ImportantToKnow(
                allergies: ["Fragrance", "Latex"], sensitivities: ["Acids over 20%"], note: "Start with warm water."
            ),
            remember: ["Extraction on the T zone only", "Prefers late afternoon", "Quiet room"],
            last: visit.map { [.written($0)] } ?? []
        )
        let unwritten = BeforeVisitSummary(
            important: .nothing, last: [.unwritten(Self.makeVisit())] + (visit.map { [.written($0)] } ?? [])
        )
        await ComponentSnapshot("BeforeVisitCard")
            .state("everything, with more in About") { context in Self.beforeVisitSection(full, context) }
            .state("first time, nothing noted") { context in
                Self.beforeVisitSection(BeforeVisitSummary(important: .nothing), context)
            }
            .state("nothing noted last time") { context in Self.beforeVisitSection(unwritten, context) }
            .state("top of the visit form") { context in
                AboutClientHeader(
                    name: "Maria Aparecida dos Santos", firstName: "Maria", summary: full, onOpen: {},
                    pills: { VisitPill(title: "Glow facial", identifier: "snapshot.service") {} }
                )
                .environment(\.locale, context.locale)
            }
            .sweep()
    }

    private static func beforeVisitSection(_ summary: BeforeVisitSummary, _ context: SnapshotContext) -> some View {
        AppointmentBeforeVisitSection(
            summary: summary, firstName: "Marina", formatters: context.formatters, now: TestClock.now,
            onOpenAbout: {}, onOpenVisit: { _ in }, onNoteVisit: { _ in }, onSendHealthForm: {}
        )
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
