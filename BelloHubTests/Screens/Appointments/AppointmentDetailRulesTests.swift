//
//  AppointmentDetailRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AppointmentDetailRules")
struct AppointmentDetailRulesTests {
    private let start = TestClock.now.addingTimeInterval(86_400)

    private func makeVisit(_ status: AppointmentStatus = .booked) -> Appointment {
        Appointment(
            clientID: UUID(), serviceName: "Facial", startsAt: start, endsAt: start.addingTimeInterval(3600),
            status: status, createdAt: TestClock.days(-1)
        )
    }

    private func makeChecklist(_ visit: Appointment, remindsPhotos: Bool) -> PreVisitChecklist {
        let service = Service(name: "Facial", durationMinutes: 60, remindBeforeAfterPhotos: remindsPhotos)
        return PreVisitChecklist.make(
            PreVisitChecklist.Input(client: makeClient(), appointment: visit, service: service), now: TestClock.now,
            calendar: TestClock.calendar()
        )
    }

    private func makeRecord(_ status: RecordStatus) -> TreatmentRecord {
        TreatmentRecord(clientID: UUID(), serviceName: "Facial", createdAt: TestClock.now, status: status)
    }

    @Test("No photo yet shows for a client with no photo on a visit ahead or done, never cancelled or missed")
    func photoLine() {
        for status in [AppointmentStatus.booked, .confirmed, .completed] {
            #expect(AppointmentDetailRules.showsPhotoLine(clientHasPhoto: false, appointment: makeVisit(status)))
            #expect(!AppointmentDetailRules.showsPhotoLine(clientHasPhoto: true, appointment: makeVisit(status)))
        }
        for status in [AppointmentStatus.cancelled, .noShow] {
            #expect(!AppointmentDetailRules.showsPhotoLine(clientHasPhoto: false, appointment: makeVisit(status)))
        }
    }

    @Test("Before you start shows while the visit holds its time, never on a closed one")
    func beforeYouStartWhileHeld() {
        #expect(AppointmentDetailRules.showsBeforeYouStart(makeVisit(.booked)))
        #expect(AppointmentDetailRules.showsBeforeYouStart(makeVisit(.confirmed)))
        for status in [AppointmentStatus.completed, .cancelled, .noShow] {
            #expect(!AppointmentDetailRules.showsBeforeYouStart(makeVisit(status)), "\(status)")
        }
    }

    @Test("The photo reminder shows when she switched it on, until the visit's record is finalized")
    func photoReminder() {
        let visit = makeVisit()
        let on = makeChecklist(visit, remindsPhotos: true)
        #expect(AppointmentDetailRules.showsPhotoReminder(checklist: on, appointment: visit, record: nil))
        let draft = makeRecord(.draft)
        #expect(AppointmentDetailRules.showsPhotoReminder(checklist: on, appointment: visit, record: draft))
        #expect(!AppointmentDetailRules.showsPhotoReminder(
            checklist: on, appointment: visit, record: makeRecord(.finalized)
        ))
        #expect(!AppointmentDetailRules.showsPhotoReminder(
            checklist: makeChecklist(visit, remindsPhotos: false), appointment: visit, record: nil
        ))
        #expect(!AppointmentDetailRules.showsPhotoReminder(checklist: on, appointment: makeVisit(.completed),
                                                           record: nil))
    }

    @Test("A patch-test line that only says the service asks for none is not shown; every other one is")
    func patchTestLine() {
        #expect(!AppointmentDetailRules.showsPatchTestLine(.notRequired))
        #expect(AppointmentDetailRules.showsPatchTestLine(.missing))
        #expect(AppointmentDetailRules.showsPatchTestLine(.stillObserving(until: TestClock.now)))
    }

    @Test("The old 'Consent signed' line hides while the service's own consent is missing (P8, D247)")
    func signedConsentLine() {
        let consent = CustomForm(
            formID: makeID(850), title: "Peel consent", createdAt: TestClock.days(-30), kind: .consent,
            consent: FormConsentText(text: "I agree.", asksSelfie: false)
        )
        let visit = makeVisit()
        var input = PreVisitChecklist.Input(
            client: makeClient(), appointment: visit,
            service: Service(name: "Facial", durationMinutes: 60, suggestedConsentID: consent.formID)
        )
        input.customForms = [consent]
        let missing = PreVisitChecklist.make(input, now: TestClock.now, calendar: TestClock.calendar())
        #expect(!AppointmentDetailRules.showsSignedConsent(missing))
        input.service = Service(name: "Facial", durationMinutes: 60)
        let none = PreVisitChecklist.make(input, now: TestClock.now, calendar: TestClock.calendar())
        #expect(AppointmentDetailRules.showsSignedConsent(none))
    }
}
