//
//  BeforeVisitCardRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BeforeVisitCardRules, BeforeVisitChecks and CoverNoticeOrder (F13, CV-AN1-AN3, decision 10)")
struct BeforeVisitCardRulesTests {
    private func makeConsent(_ id: Int, state: BeforeVisitCare.ConsentState, suggested: Bool = false)
        -> BeforeVisitCare.Consent {
        let form = CustomForm(
            formID: makeID(id), version: 1, title: "Consent \(id)", createdAt: TestClock.now, usedAt: TestClock.now,
            kind: .consent, consent: FormConsentText(text: "Words", asksSelfie: false)
        )
        return BeforeVisitCare.Consent(form: form, state: state, isSuggested: suggested)
    }

    @Test("The health form: Send or Fill in here while missing, Ask by link or Update here once due, none when current")
    func healthSteps() {
        #expect(BeforeVisitCardRules.healthSteps(.missing, showsHealth: true) == .sendOrFillHere)
        #expect(BeforeVisitCardRules.healthSteps(.update(answeredAt: TestClock.now), showsHealth: true)
            == .askOrUpdateHere)
        #expect(BeforeVisitCardRules.healthSteps(.current(answeredAt: TestClock.now), showsHealth: true) == nil)
        #expect(BeforeVisitCardRules.healthSteps(.missing, showsHealth: false) == nil, "a closed visit asks nothing")
    }

    @Test("CV-AN3: up to date only when the form is current, no consent waits and no check asks")
    func upToDate() {
        let current = BeforeVisitCare(health: .current(answeredAt: TestClock.now), consents: [
            makeConsent(1, state: .signed(signedAt: TestClock.now), suggested: true)
        ])
        #expect(BeforeVisitCardRules.isUpToDate(care: current, checks: [], showsHealth: true))
        let unsigned = BeforeVisitCare(health: .current(answeredAt: TestClock.now), consents: [
            makeConsent(1, state: .unsigned, suggested: true)
        ])
        #expect(!BeforeVisitCardRules.isUpToDate(care: unsigned, checks: [], showsHealth: true))
        #expect(!BeforeVisitCardRules.isUpToDate(
            care: current, checks: [BeforeVisitCheck(kind: .patchMissing)], showsHealth: true
        ))
        let missing = BeforeVisitCare(health: .missing, consents: [])
        #expect(!BeforeVisitCardRules.isUpToDate(care: missing, checks: [], showsHealth: true))
    }

    @Test("What is fine leaves the card: no 'nothing matches', no 'no reaction', no 'no form to compare' line")
    func checksDropWhatIsFine() {
        let clear = BeforeVisitChecks.make(
            contraindications: .clear(unchecked: []), patchTest: .clear(testedAt: TestClock.now)
        )
        #expect(clear.isEmpty)
        #expect(BeforeVisitChecks.make(contraindications: .noHealthForm, patchTest: .notRequired).isEmpty)
        let match = ContraindicationLine.answer(question: "Pregnant?", option: "Yes")
        let checks = BeforeVisitChecks.make(contraindications: .warnings([match], unchecked: []), patchTest: .missing)
        #expect(checks.map(\.kind) == [.contraindications([match]), .patchMissing])
        #expect(checks.last?.recordsStart == .patchTest)
        #expect(checks.first?.recordsStart == nil)
    }

    @Test("A patch test still watched, not noted or with a reaction asks for her")
    func patchStates() {
        let day = TestClock.now
        #expect(BeforeVisitChecks.make(contraindications: .noneListed, patchTest: .stillObserving(until: day))
            .map(\.kind) == [.patchObserving(until: day)])
        #expect(BeforeVisitChecks.make(contraindications: .noneListed, patchTest: .resultNotNoted(checkAt: day))
            .map(\.kind) == [.patchNotNoted(checkAt: day)])
    }

    @Test("Decision 10: after the allergy, the health form's step, then what is new, then a photo; one at a time")
    func coverNotices() {
        #expect(CoverNoticeOrder.second(showsHealthForm: true, hasNews: true, hasPhotoOffer: true) == .healthForm)
        #expect(CoverNoticeOrder.second(showsHealthForm: false, hasNews: true, hasPhotoOffer: true) == .news)
        #expect(CoverNoticeOrder.second(showsHealthForm: false, hasNews: false, hasPhotoOffer: true) == .photo)
        #expect(CoverNoticeOrder.second(showsHealthForm: false, hasNews: false, hasPhotoOffer: false) == nil)
    }

    @Test("The note for this visit is trimmed; an empty one is no note")
    func visitNote() {
        let summary = BeforeVisitSummary(important: .nothing)
        #expect(BeforeVisitAbout(summary: summary, note: "  Peel questions \n", now: TestClock.now).visitNote
            == "Peel questions")
        #expect(BeforeVisitAbout(summary: summary, note: "   ", now: TestClock.now).visitNote == nil)
        #expect(BeforeVisitAbout(summary: summary, note: nil, now: TestClock.now).isEmpty)
    }

    @Test("The service's before-and-after photo reminder reaches the checklist only when she switched it on (WORK-17)")
    func photoReminder() {
        let client = makeClient()
        let start = TestClock.now.addingTimeInterval(86_400)
        let visit = Appointment(
            clientID: client.id, serviceName: "Facial", startsAt: start, endsAt: start.addingTimeInterval(3600),
            createdAt: TestClock.days(-1)
        )
        func checklist(_ service: Service?) -> PreVisitChecklist {
            PreVisitChecklist.make(
                PreVisitChecklist.Input(client: client, appointment: visit, service: service), now: TestClock.now,
                calendar: TestClock.calendar()
            )
        }
        #expect(checklist(Service(name: "Facial", durationMinutes: 60, remindBeforeAfterPhotos: true)).remindsPhotos)
        #expect(!checklist(Service(name: "Facial", durationMinutes: 60)).remindsPhotos)
        #expect(!checklist(nil).remindsPhotos)
    }

    @Test("D312: the talk answer reads as a past fact in the record and asks for her chat; irritation does not")
    func talkAnswer() {
        #expect(CheckinFeeling.reaction.asksToTalk)
        #expect(CheckinFeeling.reaction.needsAttention, "it keeps the attention styling")
        #expect(!CheckinFeeling.irritated.asksToTalk)
        let talk = CheckinFeeling.reaction
        #expect(String(localized: talk.title) != String(localized: talk.cardTitle))
        let irritated = CheckinFeeling.irritated
        #expect(String(localized: irritated.title) == String(localized: irritated.cardTitle))
    }

    @Test("CV-AN4: Done that fails says so in its own words; the rest say the change was not saved")
    func failedActionWords() {
        #expect(AppointmentFailedAction.complete.message.key == "beforeVisit.markFailed")
        #expect(AppointmentFailedAction.confirmed.message.key == "appointment.error.action")
    }
}
