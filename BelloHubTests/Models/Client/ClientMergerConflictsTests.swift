//
//  ClientMergerConflictsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// CLI-03: a merge never drops a value silently; it asks only when both profiles have a different one.
@Suite("ClientMerger conflicts")
struct ClientMergerConflictsTests {
    @Test("Two different phones, e-mails, names and birthdays are the questions; the rest is not asked")
    func realConflicts() {
        var kept = makeListedClient(name: "Ana Costa", phone: "+5511981234410", email: "ana@kept.com")
        kept.birthday = Birthday(month: 3, day: 14)
        var other = makeListedClient(name: "Ana C.", phone: "+5511970001111", email: "ana@other.com")
        other.birthday = Birthday(month: 4, day: 2)

        #expect(ClientMerger.conflicts(keeping: kept, merging: other) == [.name, .phone, .email, .birthday])
    }

    @Test("The same value written another way, or a value only one profile has, is no conflict")
    func sameOrMissingIsNoConflict() {
        var kept = makeListedClient(name: "Ana Costa", phone: "+5511981234410", email: "Ana@Mail.com")
        kept.birthday = Birthday(month: 3, day: 14)
        var other = makeListedClient(name: "ana costa ", phone: "+5511981234410", email: "ana@mail.com")
        other.birthday = Birthday(month: 3, day: 14, year: 1990)
        let empty = makeListedClient(name: "Ana Costa")

        #expect(ClientMerger.conflicts(keeping: kept, merging: other).isEmpty)
        #expect(ClientMerger.conflicts(keeping: empty, merging: other).isEmpty)
        #expect(ClientMerger.merged(keeping: kept, merging: other).birthday == Birthday(month: 3, day: 14, year: 1990),
                "the same day keeps the year the other profile knew")
    }

    @Test("Her choice decides each conflicting field; without one the kept profile's value stays")
    func choicesDecide() {
        let kept = makeListedClient(name: "Ana Costa", phone: "+5511981234410", email: "ana@kept.com")
        let other = makeListedClient(name: "Ana C.", phone: "+5511970001111", email: "ana@other.com")

        let taken = ClientMerger.merged(keeping: kept, merging: other, takingFromMerged: [.phone])
        let untouched = ClientMerger.merged(keeping: kept, merging: other)

        #expect(taken.phoneE164 == "+5511970001111" && taken.email == "ana@kept.com" && taken.name == "Ana Costa")
        #expect(untouched.phoneE164 == "+5511981234410")
    }

    @Test("The merged profile's phone is kept when the kept one has none (the reported loss)")
    func mergedPhoneIsKept() {
        let kept = makeListedClient(name: "Ana Costa", email: "ana@kept.com")
        let other = makeListedClient(name: "Ana Costa", phone: "+5511970001111")

        let result = ClientMerger.merged(keeping: kept, merging: other, takingFromMerged: [.email])

        #expect(result.phoneE164 == "+5511970001111")
        #expect(result.email == "ana@kept.com", "a choice for a field that is not in conflict changes nothing")
    }
}
