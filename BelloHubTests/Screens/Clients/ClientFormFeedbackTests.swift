//
//  ClientFormFeedbackTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientFormFeedback")
struct ClientFormFeedbackTests {
    @Test("A plain edit says Saved; a switch change says the booking page follows, or waits for the network")
    func afterUpdate() {
        let ana = makeListedClient(name: "Ana Costa", phone: "+5511981234410")
        var renamed = ana
        renamed.name = "Ana C. Costa"
        var stopped = ana
        stopped.onlineBookingStopped = true

        #expect(ClientFormFeedback.afterUpdate(from: ana, to: renamed, networkWaits: false) == .saved)
        #expect(ClientFormFeedback.afterUpdate(from: ana, to: stopped, networkWaits: false) == .savedBookingPage)
        #expect(ClientFormFeedback.afterUpdate(from: ana, to: stopped, networkWaits: true) == .savedWaiting)
        // No booking server: nothing goes out, so nothing is claimed.
        #expect(ClientFormFeedback.afterUpdate(from: ana, to: stopped, networkWaits: nil) == .saved)
    }

    @Test("A client with no phone never says the booking page follows: the server knows clients by phone")
    func noPhoneNoBookingPage() {
        let ana = makeListedClient(name: "Ana Costa", phone: nil)
        var stopped = ana
        stopped.onlineBookingStopped = true
        #expect(ClientFormFeedback.afterUpdate(from: ana, to: stopped, networkWaits: false) == .saved)
    }

    @Test("A deletion always says \"from this iPhone\" and waits only when something is queued for the server")
    func afterDeletion() {
        #expect(ClientFormFeedback.afterDeletion(serverActions: 2, networkWaits: false) == .deleted)
        #expect(ClientFormFeedback.afterDeletion(serverActions: 2, networkWaits: true) == .deletedWaiting)
        #expect(ClientFormFeedback.afterDeletion(serverActions: 0, networkWaits: true) == .deleted)
    }

    @Test("Each toast has its pill: done, sent, waiting or problem, and words in English")
    func kindsAndWords() {
        #expect(ClientFormFeedback.archived.feedback.toastKind == .done)
        #expect(ClientFormFeedback.savedBookingPage.feedback.toastKind == .sent)
        #expect(ClientFormFeedback.deletedWaiting.feedback.toastKind == .waiting)
        #expect(ClientFormFeedback.checkFields.feedback == .needsAttention)
        #expect(ClientFormFeedback.tagFailed.feedback == .failed)
        for feedback in ClientFormFeedback.allCases {
            #expect(!feedback.text.isEmpty && !feedback.text.hasPrefix("toast."), "\(feedback)")
        }
        #expect(ClientFormFeedback.deleted.text == "Deleted from this iPhone and iCloud")
    }
}
