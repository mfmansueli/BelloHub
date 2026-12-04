//
//  AppointmentSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The appointment screen's parts (D127, D166) in every snapshot cell (`ComponentSnapshot`): the header with its chips
/// and plan chip, the round actions, the pinned step, the line of getting ready (the reminder, the photo reminder, the
/// checks with their steps, a signed consent), the last visit with what she wrote, the rows at the end, and the share
/// fallback row, with long names and words.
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

    @Test("The visit's header fits in every language, theme, text size and width")
    func header() async {
        await ComponentSnapshot("AppointmentHeader")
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
            AppointmentHeader(
                client: client, appointment: visit, isFirstVisit: isFirst, plan: plan, formatters: context.formatters,
                now: TestClock.now, onOpenClient: {}
            )
            AppointmentHeaderDetails(
                client: client, appointment: visit, isFirstVisit: isFirst, plan: plan, formatters: context.formatters,
                now: TestClock.now
            )
        }
        .environment(\.locale, context.locale)
    }

    @Test("The round actions and the rows at the end fit in every language, theme, text size and width")
    func actions() async {
        let layouts = [
            AppointmentActionLayout(
                primary: .registerVisit, quick: [.complete, .message],
                secondary: [.runningLate, .reschedule, .noShow, .cancel]
            ),
            AppointmentActionLayout(primary: .bookAgain, quick: [.message], secondary: [.undoNoShow])
        ]
        await ComponentSnapshot("AppointmentRoundRow")
            .state("during the visit") { context in Self.round(layouts[0], context) }
            .state("after a no-show") { context in Self.round(layouts[1], context) }
            .sweep()
        await ComponentSnapshot("AppointmentPrimaryBar")
            .state("register") { context in Self.bar(.registerVisit, context) }
            .state("mark as completed") { context in Self.bar(.complete, context) }
            .state("a new time") { context in Self.bar(.bookAgain, context) }
            .sweep()
        await ComponentSnapshot("AppointmentMoreSection")
            .state("during the visit, history, consent missing") { context in
                Self.more(layouts[0], showsNoShowHistory: true, context)
            }
            .state("after a no-show") { context in Self.more(layouts[1], context) }
            .sweep()
    }

    private static func round(_ layout: AppointmentActionLayout, _ context: SnapshotContext) -> some View {
        AppointmentRoundRow(
            actions: AppointmentRoundActions(layout).round, isWorking: false, onAction: { _ in }
        )
        .environment(\.locale, context.locale)
    }

    private static func bar(_ action: AppointmentAction, _ context: SnapshotContext) -> some View {
        AppointmentPrimaryBar(
            action: action, isWorking: false, offersToRegister: .constant(false), onRegisterNow: {},
            onAction: { _ in }
        )
        .environment(\.locale, context.locale)
    }

    private static func more(
        _ layout: AppointmentActionLayout, showsNoShowHistory: Bool = false, _ context: SnapshotContext
    ) -> some View {
        // No NavigationStack around it: a stack drawn at the size it needs is one line high, which cut every word of
        // the card after its first letter. The no-show history link is drawn the same without one.
        AppointmentMoreSection(
            clientID: UUID(), actions: AppointmentRoundActions(layout).rest,
            showsNoShowHistory: showsNoShowHistory, isConsentMissing: true, isWorking: false, onOpenHealth: {},
            onAction: { _ in }
        )
        .environment(\.locale, context.locale)
    }

    @Test("The line of getting ready fits in every language, theme, text size and width")
    func readyLine() async {
        let visit = Self.makeVisit()
        await ComponentSnapshot("AppointmentReadyLine")
            .state("reminder waiting, photo reminder, checks with steps") { context in
                Self.ready(
                    visit, reminder: .waiting(.conversationOpened(at: TestClock.days(-2))),
                    checklist: Self.makeChecklist(visit), sendsForm: true, context
                )
            }
            .state("a first visit: the form is offered above") { context in
                Self.ready(
                    visit, reminder: .confirmed(at: TestClock.days(-1)),
                    checklist: Self.makeChecklist(visit, consents: [makeConsent()]), sendsForm: false, context
                )
            }
            .sweep()
    }

    private static func ready(
        _ visit: Appointment, reminder: AppointmentReminder, checklist: PreVisitChecklist, sendsForm: Bool,
        _ context: SnapshotContext
    ) -> some View {
        AppointmentReadyLine(
            reminder: reminder, checklist: checklist, serviceName: visit.serviceName, showsPhotoReminder: sendsForm,
            formatters: context.formatters, now: TestClock.now,
            actions: AppointmentReadyLine.Actions(onSendHealthForm: sendsForm ? {} : nil), showsHealthForm: sendsForm
        )
        .environment(\.locale, context.locale)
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

    @Test("The share fallback row fits in every language, theme, text size and width")
    func lines() async {
        await ComponentSnapshot("AppointmentLines")
            .state("share fallback") { _ in
                ShareFallbackCard(text: "See you tomorrow at 15:00.")
            }
            .sweep()
    }
}
