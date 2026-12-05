//
//  SavedProgressTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("SavedProgress")
struct SavedProgressTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test("The next appointment is the first one ahead that still holds its time, never the visit itself")
    func nextAppointment() {
        let client = UUID()
        let visit = makeAppointment(clientID: client, daysFromNow: 1, status: .booked)
        let cancelled = makeAppointment(clientID: client, daysFromNow: 2, status: .cancelled)
        let later = makeAppointment(clientID: client, daysFromNow: 9, status: .booked)
        let sooner = makeAppointment(clientID: client, daysFromNow: 5, status: .confirmed)
        let all = [visit, cancelled, later, sooner]
        #expect(SavedProgress.nextAppointment(in: all, besides: visit.id, now: TestClock.now)?.id == sooner.id)
        #expect(SavedProgress.nextAppointment(in: [visit, cancelled], besides: visit.id, now: TestClock.now) == nil)
    }

    @Test("Only an aftercare chat opened after the visit was saved checks the step")
    func aftercare() {
        let before = makeLog("aftercare", at: now.addingTimeInterval(-60))
        let other = makeLog("winBack", at: now.addingTimeInterval(60))
        let after = makeLog("aftercare", at: now.addingTimeInterval(60))
        #expect(!SavedProgress.openedAftercare(in: [before, other], since: now))
        #expect(SavedProgress.openedAftercare(in: [before, other, after], since: now))
    }

    @Test("Nothing is checked that the app does not know")
    func done() {
        #expect(SavedProgress().done.isEmpty)
        var progress = SavedProgress()
        progress.savedPost = true
        progress.wroteReaction = true
        #expect(progress.done == [.createPost, .logReaction])
    }

    private func makeLog(_ template: String, at date: Date) -> MessageLog {
        MessageLog(id: UUID(), clientID: UUID(), channel: .whatsapp, template: template, openedAt: date)
    }
}
