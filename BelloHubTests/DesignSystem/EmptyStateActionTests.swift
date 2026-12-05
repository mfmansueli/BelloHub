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
    func arranged() {
        let actions: [EmptyStateAction] = [
            .tertiary(Text(verbatim: "Contact us"), id: "contact") {},
            .secondary(Text(verbatim: "Import clients"), id: "import") {},
            .primary(Text(verbatim: "Add client"), id: "add") {},
            .share(Text(verbatim: "Share your booking link"), text: "Book online:\nhttps://example.com", id: "share")
        ]
        let arranged = EmptyStateAction.arranged(actions)
        #expect(arranged.glass.map(\.id) == ["add", "import"])
        #expect(arranged.tertiary.map(\.id) == ["contact", "share"])
    }

    @Test("Choices stay in the host's order, apart from the buttons, and a choice can share a text")
    func choices() {
        let actions: [EmptyStateAction] = [
            .choice(
                Text(verbatim: "Import clients"), subtitle: Text(verbatim: "From contacts"), icon: .download,
                area: .clients, badge: Text(verbatim: "Fastest"), id: "import"
            ) {},
            .primary(Text(verbatim: "Retry"), id: "retry") {},
            .choice(
                Text(verbatim: "Share your link"), subtitle: Text(verbatim: "Who books joins"), icon: .link,
                area: .agenda, id: "share", share: "Book online:\nhttps://example.com"
            )
        ]
        let arranged = EmptyStateAction.arranged(actions)
        #expect(arranged.choices.map(\.id) == ["import", "share"])
        #expect(arranged.glass.map(\.id) == ["retry"])
        #expect(arranged.tertiary.isEmpty)
        guard case .share(let text) = arranged.choices[1].kind else {
            Issue.record("The share choice should share its text")
            return
        }
        #expect(text.hasSuffix("https://example.com"))
    }

    @Test("No actions, no buttons")
    func none() {
        let arranged = EmptyStateAction.arranged([])
        #expect(arranged.choices.isEmpty)
        #expect(arranged.glass.isEmpty)
        #expect(arranged.tertiary.isEmpty)
    }
}
