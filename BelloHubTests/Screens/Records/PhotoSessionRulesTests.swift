//
//  PhotoSessionRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhotoSessionRules")
struct PhotoSessionRulesTests {
    private let client = UUID()

    private func makeVisit(
        daysAgo: Int, service: String = "Chemical peel", plan: UUID? = nil, appointment: UUID? = nil,
        status: RecordStatus = .finalized, kinds: [PhotoKind] = [.progress]
    ) -> VisitSummary {
        let id = UUID()
        let date = TestClock.days(-daysAgo)
        let record = TreatmentRecord(
            id: id, clientID: client, appointmentID: appointment, serviceName: service, createdAt: date,
            performedAt: date, status: status, sessionPlanID: plan
        )
        let photos = kinds.enumerated().map { index, kind in
            makePhoto(clientID: client, recordID: id, takenAt: date.addingTimeInterval(Double(index)), kind: kind)
        }
        return VisitSummary(
            record: record, visitDate: RecordVisitDate(date: date, source: .recorded), photos: photos, incidents: [],
            state: .locked, summary: nil
        )
    }

    private func makePlan(name: String = "", service: String? = "Chemical peel") -> SessionPlan {
        SessionPlan(
            clientID: client, name: name, serviceName: service, totalSessions: 6, intervalWeeks: 3,
            startDate: TestClock.days(-90), remindToRebook: false
        )
    }

    private func series(
        _ visits: [VisitSummary], plans: [SessionPlan] = [], bookings: [Appointment] = []
    ) -> [PhotoSessionSeries] {
        PhotoSessionRules.series(visits: visits, plans: plans, appointments: bookings)
    }

    @Test("One session, or photos in one session only, is no treatment in sessions")
    func oneSession() {
        #expect(series([]).isEmpty)
        #expect(series([makeVisit(daysAgo: 1, kinds: [.before, .after])]).isEmpty)
        #expect(series([makeVisit(daysAgo: 1), makeVisit(daysAgo: 20, kinds: [])]).isEmpty)
    }

    @Test("Visits of one service go together, whatever their case or accents; a draft is not a session yet")
    func byService() throws {
        let newest = makeVisit(daysAgo: 1, service: "Peeling químico")
        let found = series([
            makeVisit(daysAgo: 0, service: "Peeling químico", status: .draft), newest,
            makeVisit(daysAgo: 30, service: "peeling quimico "), makeVisit(daysAgo: 10, service: "Brow design")
        ])
        let only = try #require(found.first)
        #expect(found.count == 1)
        #expect(only.sessionCount == 2 && only.newestVisitID == newest.id && only.photos.count == 2)
        #expect(only.title == "Peeling químico" && only.clientID == client)
    }

    @Test("A plan joins its visits by their record or their booking, under her own name; the post keeps the service")
    func byPlan() throws {
        let plan = makePlan(name: "Face, winter")
        let booking = Appointment(
            clientID: client, serviceName: "Chemical peel", startsAt: TestClock.days(-25),
            endsAt: TestClock.days(-25).addingTimeInterval(3_600), sessionPlanID: plan.id,
            createdAt: TestClock.days(-30)
        )
        let found = series(
            [makeVisit(daysAgo: 1, plan: plan.id), makeVisit(daysAgo: 25, appointment: booking.id)], plans: [plan],
            bookings: [booking]
        )
        let only = try #require(found.first)
        #expect(found.count == 1 && only.title == "Face, winter" && only.procedure == "Chemical peel")
    }

    @Test("A visit outside the plan stays outside it, even of the same service")
    func planApart() {
        let plan = makePlan()
        let found = series([
            makeVisit(daysAgo: 1, plan: plan.id), makeVisit(daysAgo: 20, plan: plan.id), makeVisit(daysAgo: 40)
        ], plans: [plan])
        #expect(found.count == 1 && found.first?.sessionCount == 2)
    }

    @Test("The first session shows where she started, the last what it became, the ones between the progress")
    func photoPerSession() throws {
        let kinds: [PhotoKind] = [.before, .progress, .after]
        let visits = [3, 20, 40].map { makeVisit(daysAgo: $0, kinds: kinds) }
        let only = try #require(series(visits).first)
        #expect(only.photos.map(\.kind) == [.before, .progress, .after])
        #expect(only.photos.map(\.recordID) == visits.reversed().map(\.id))
    }

    @Test("With more than four sessions: the first, the last and two evenly between, oldest first")
    func fourAtMost() throws {
        let visits = (0..<6).map { makeVisit(daysAgo: $0 * 10) }
        let only = try #require(series(visits).first)
        #expect(only.sessionCount == 6 && only.photos.count == 4)
        #expect(only.photos.map(\.recordID) == [visits[5].id, visits[3].id, visits[2].id, visits[0].id])
        #expect(only.photos.map { only.sessionNumbers[$0.id] } == [1, 3, 4, 6])
        #expect(PhotoSessionRules.picked(4, of: 6) == [0, 2, 3, 5])
        #expect(PhotoSessionRules.picked(4, of: 3) == [0, 1, 2])
        #expect(PhotoSessionRules.picked(4, of: 9).first == 0 && PhotoSessionRules.picked(4, of: 9).last == 8)
    }

    @Test("A session with no photo still counts in the numbers of the others")
    func numbersCountEverySession() throws {
        let visits = [makeVisit(daysAgo: 1), makeVisit(daysAgo: 20, kinds: []), makeVisit(daysAgo: 40)]
        let only = try #require(series(visits).first)
        #expect(only.photos.map { only.sessionNumbers[$0.id] } == [1, 3])
    }

    @Test("A visit whose photos are all in a sessions row needs no card; one with another photo, or no visit, does")
    func covered() throws {
        let visits = [3, 20].map { makeVisit(daysAgo: $0) } + [makeVisit(daysAgo: 40, kinds: [.before, .progress])]
        let found = series(visits)
        let groups = visits.map { PhotoGroup(visit: $0, photos: $0.photos) }
        #expect(groups.map { PhotoSessionRules.covers($0, in: found) } == [true, true, false])
        let unlinked = PhotoGroup(visit: nil, photos: visits[0].photos)
        #expect(!PhotoSessionRules.covers(unlinked, in: found))
        #expect(!PhotoSessionRules.covers(groups[0], in: []))
    }

    @Test("The treatment with the latest photo comes first")
    func newestFirst() {
        let found = series([
            makeVisit(daysAgo: 1, service: "Laser"), makeVisit(daysAgo: 5), makeVisit(daysAgo: 30, service: "Laser"),
            makeVisit(daysAgo: 35)
        ])
        #expect(found.map(\.title) == ["Laser", "Chemical peel"])
    }
}
