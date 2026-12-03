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
        #expect(SavedNextSteps.make(hasBooking: false, withReaction: false, canRemind: true) == [.bookReturn])
    }

    @Test("A booked visit: the return, then the aftercare")
    func booked() {
        #expect(SavedNextSteps.make(hasBooking: true, withReaction: false, canRemind: true)
            == [.bookReturn, .sendAftercare])
    }

    @Test("After a reaction: note it, and the reminder when notifications can reach her; booking is offered once")
    func reaction() {
        #expect(SavedNextSteps.make(hasBooking: false, withReaction: true, canRemind: true)
            == [.bookReturn, .logReaction, .remindTomorrow])
        #expect(SavedNextSteps.make(hasBooking: false, withReaction: true, canRemind: false)
            == [.bookReturn, .logReaction])
    }

    @Test("A before and after offers the post last: what the client needs goes first (10Q)")
    func createPost() {
        #expect(SavedNextSteps.make(hasPair: true, hasBooking: true, withReaction: false, canRemind: true)
            == [.bookReturn, .sendAftercare, .createPost])
        #expect(SavedNextSteps.make(hasPair: true, hasBooking: false, withReaction: true, canRemind: true)
            == [.bookReturn, .logReaction, .remindTomorrow, .createPost])
        #expect(!SavedNextSteps.make(hasPair: false, hasBooking: true, withReaction: false, canRemind: false)
            .contains(.createPost))
    }

    @Test("The next step is the first that is not done, and none once all are")
    func current() {
        let steps = SavedNextSteps.make(hasPair: true, hasBooking: true, withReaction: false, canRemind: true)
        #expect(SavedNextSteps.current(steps, done: []) == .bookReturn)
        #expect(SavedNextSteps.current(steps, done: [.bookReturn]) == .sendAftercare)
        #expect(SavedNextSteps.current(steps, done: [.sendAftercare]) == .bookReturn)
        #expect(SavedNextSteps.current(steps, done: Set(steps)) == nil)
    }
}
