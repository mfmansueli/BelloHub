//
//  LinkAddressCheckerTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("LinkAddressChecker")
struct LinkAddressCheckerTests {
    private func makeChecker(answer: SlugAvailability?, draft: String = "") -> LinkAddressChecker {
        LinkAddressChecker(draft: draft, debounce: .zero) { _ in
            guard let answer else { throw BookingRepositoryError.notPublishedYet }
            return answer
        }
    }

    @Test("Checking the shown link at once: free, taken, or not checked when offline")
    func checkShown() async {
        let free = makeChecker(answer: .available, draft: "maria-beauty")
        await free.checkShown()
        #expect(free.status == .available && free.isUsable)

        let taken = makeChecker(answer: .taken, draft: "maria")
        await taken.checkShown()
        #expect(taken.status == .taken && !taken.isUsable)

        let offline = makeChecker(answer: nil, draft: "maria")
        await offline.checkShown()
        #expect(offline.status == .unchecked && offline.isUsable, "the server decides when she goes online")
    }

    @Test("Typing cleans the text and checks it after the pause; a broken address is not usable")
    func typing() async {
        let checker = makeChecker(answer: .available)
        checker.update("Maria Beauty")
        #expect(checker.draft == "maria-beauty")
        await Wait.untilMain { checker.status == .available }
        #expect(checker.isUsable)

        checker.update("ab")
        #expect(!checker.isUsable)
    }

    @Test("Showing a link drops the last check")
    func show() async {
        let checker = makeChecker(answer: .taken, draft: "maria")
        await checker.checkShown()
        checker.show("maria-silva")
        #expect(checker.draft == "maria-silva" && checker.status == .idle)
    }
}
