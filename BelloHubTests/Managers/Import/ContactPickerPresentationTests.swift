//
//  ContactPickerPresentationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// The rule the contact picker host follows: one picker at a time, shown when asked, closed when no longer asked.
@Suite("ContactPickerPresentation")
struct ContactPickerPresentationTests {
    @Test("A request with no picker on screen shows the picker")
    func requestShows() {
        #expect(ContactPickerPresentation.action(isRequested: true, isShowing: false) == .present)
    }

    @Test("A request while the picker is already up shows nothing more")
    func secondRequestKeepsOnePicker() {
        #expect(ContactPickerPresentation.action(isRequested: true, isShowing: true) == .none)
    }

    @Test("A picker still up when the import stops asking is closed")
    func withdrawnRequestCloses() {
        #expect(ContactPickerPresentation.action(isRequested: false, isShowing: true) == .dismiss)
    }

    @Test("Nothing asked and nothing showing does nothing")
    func idleDoesNothing() {
        #expect(ContactPickerPresentation.action(isRequested: false, isShowing: false) == .none)
    }
}
