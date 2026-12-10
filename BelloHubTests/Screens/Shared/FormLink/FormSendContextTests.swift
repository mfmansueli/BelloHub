//
//  FormSendContextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D220: the record's send asks only what; the forms' send asks who first.
@Suite("FormSendContext")
struct FormSendContextTests {
    @Test("With no client and no link it is the forms' path; a client or a link makes it the record's")
    func make() {
        #expect(FormSendContext.make(clientID: nil, linkID: nil) == .forms)
        #expect(FormSendContext.make(clientID: makeID(1), linkID: nil) == .record)
        #expect(FormSendContext.make(clientID: nil, linkID: makeID(2)) == .record)
    }
}
