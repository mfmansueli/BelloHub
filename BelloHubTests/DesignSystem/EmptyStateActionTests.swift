//
//  EmptyStateActionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

@MainActor
@Suite("EmptyStateAction")
struct EmptyStateActionTests {
    @Test("Glass buttons come primary first whatever the host's order; tertiary ones go under them in order")
    func arranged() throws {
        let url = try #require(URL(string: "https://example.com"))
        let actions: [EmptyStateAction] = [
            .tertiary(Text(verbatim: "Contact us"), id: "contact") {},
            .secondary(Text(verbatim: "Import clients"), id: "import") {},
            .primary(Text(verbatim: "Add client"), id: "add") {},
            .share(Text(verbatim: "Share your booking link"), url: url, id: "share")
        ]
        let arranged = EmptyStateAction.arranged(actions)
        #expect(arranged.glass.map(\.id) == ["add", "import"])
        #expect(arranged.tertiary.map(\.id) == ["contact", "share"])
    }

    @Test("No actions, no buttons")
    func none() {
        let arranged = EmptyStateAction.arranged([])
        #expect(arranged.glass.isEmpty)
        #expect(arranged.tertiary.isEmpty)
    }
}
