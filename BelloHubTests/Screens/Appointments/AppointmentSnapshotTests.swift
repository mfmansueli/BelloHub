//
//  AppointmentSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The appointment screen's parts (D127, D166) in every snapshot cell (`ComponentSnapshot`): the header with its chips
/// and plan chip, the round actions, the pinned step, the one "Before you start" card (what to read, the note for this
/// visit, the health form, the consent, the checks and the reminder), the rows at the end, and the share fallback row,
/// with long names and words.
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

    @Test("Before you start (F13, CV-AN1-AN3) fits in every language, theme, text size and width")
    func beforeYouStart() async {
        let visit = Self.makeVisit()
        let last = Self.makeLastVisit()
        let returning = BeforeVisitSummary(
            important: ImportantToKnow(
                allergies: ["Fragrance", "Latex"], sensitivities: ["Acids over 20%"], note: "Start with warm water."
            ),
            remember: ["Extraction on the T zone only", "Prefers late afternoon", "Quiet room"],
            last: last.map { [.written($0)] } ?? []
        )
        let unwritten = BeforeVisitSummary(
            important: .nothing, last: [.unwritten(Self.makeVisit())] + (last.map { [.written($0)] } ?? [])
        )
        let consent = Self.makeConsentForm()
        await ComponentSnapshot("BeforeVisitCareCard")
            .state("AN1 first visit: the client's note, form and consent missing") { context in
                Self.card(
                    BeforeVisitCare(health: .missing, consents: [
                        BeforeVisitCare.Consent(form: consent, state: .unsigned, isSuggested: true)
                    ]),
                    about: BeforeVisitAbout(
                        summary: BeforeVisitSummary(important: .nothing),
                        note: "Tenho pele sensível e é minha primeira vez", noteByClient: true, now: TestClock.now
                    ), context
                )
            }
            .state("AN2 returning: time to update, the text changed, a patch test to record") { context in
                Self.card(
                    BeforeVisitCare(health: .update(answeredAt: TestClock.days(-200)), consents: [
                        BeforeVisitCare.Consent(
                            form: consent, state: .newVersion(signedVersion: 1, signedAt: TestClock.days(-90)),
                            isSuggested: true
                        )
                    ]),
                    about: BeforeVisitAbout(summary: returning, now: TestClock.now, onOpenAbout: {}),
                    checks: [BeforeVisitCheck(kind: .patchMissing)], serviceName: visit.serviceName, context
                )
            }
            .state("AN3 up to date, nothing written last time, with the reminder") { context in
                Self.card(
                    BeforeVisitCare(health: .current(answeredAt: TestClock.days(-20)), consents: []),
                    about: BeforeVisitAbout(summary: unwritten, now: TestClock.now, onOpenLast: { _ in }),
                    reminder: .waiting(.conversationOpened(at: TestClock.days(-2))), context
                )
            }
            .state("the reminder not sent in time, Call beside it") { context in
                Self.card(
                    BeforeVisitCare(health: .current(answeredAt: TestClock.days(-20)), consents: []),
                    about: BeforeVisitAbout(summary: unwritten, now: TestClock.now), reminder: .missed, context
                )
            }
            .sweep()
    }

    @Test("The health form notice (A30, D313) fits in every language, theme, text size and width")
    func healthFormNotice() async {
        await ComponentSnapshot("HealthFormNotice")
            .state("a new client's record") { context in
                HealthFormNotice(
                    clientID: makeID(900), firstName: "Maria Aparecida", identifierPrefix: "clientProfile", onDone: {}
                )
                .environment(\.locale, context.locale)
            }
            .sweep()
    }

    private static func makeConsentForm() -> CustomForm {
        CustomForm(
            formID: makeID(801), version: 2, title: "Consentimento de limpeza de pele profunda",
            createdAt: TestClock.now, usedAt: TestClock.now, kind: .consent,
            consent: FormConsentText(text: "Words", asksSelfie: false)
        )
    }

    private static func card(
        _ care: BeforeVisitCare, about: BeforeVisitAbout, checks: [BeforeVisitCheck] = [], serviceName: String = "",
        reminder: AppointmentReminder = .notSent, _ context: SnapshotContext
    ) -> some View {
        BeforeVisitCareCard(
            care: care, client: makeClient(name: "Maria Aparecida dos Santos"), formatters: context.formatters,
            identifierPrefix: "appointment", about: about, checks: checks, serviceName: serviceName,
            showsUpToDate: true, hasExtra: reminder != .notSent
        ) {
            if reminder != .notSent {
                AppointmentReminderRow(
                    reminder: reminder, formatters: context.formatters, onConfirmed: {}, onMarkSent: {}, onRemind: {}
                )
                .padding(Spacing.md)
            }
        }
        .environment(\.locale, context.locale)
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
