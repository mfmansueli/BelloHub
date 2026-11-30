//
//  SavedNextStepsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("SavedNextSteps")
struct SavedNextStepsTests {
    @Test("A visit with no booking offers the return only")
    func noBooking() {
        #expect(SavedNextSteps.make(hasBooking: false, offersMarkDone: false, withReaction: false, canRemind: true)
            == [.bookReturn])
    }

    @Test("A booked visit: aftercare first, then the return, then mark the booking done")
    func booked() {
        #expect(SavedNextSteps.make(hasBooking: true, offersMarkDone: true, withReaction: false, canRemind: true)
            == [.sendAftercare, .bookReturn, .markDone])
    }

    @Test("After a reaction: note it, a check visit, and the reminder when notifications can reach her")
    func reaction() {
        #expect(SavedNextSteps.make(hasBooking: false, offersMarkDone: false, withReaction: true, canRemind: true)
            == [.bookReturn, .logReaction, .bookCheck, .remindTomorrow])
        #expect(SavedNextSteps.make(hasBooking: false, offersMarkDone: false, withReaction: true, canRemind: false)
            == [.bookReturn, .logReaction, .bookCheck])
    }
}
