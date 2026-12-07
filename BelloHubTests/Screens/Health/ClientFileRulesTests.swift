//
//  ClientFileRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientFileRules")
struct ClientFileRulesTests {
    private let document = ConsentDocument(
        kind: .file, fileName: "blood.pdf", contentType: "com.adobe.pdf", data: Data([1, 2])
    )

    private func kinds() -> [ClientFileKind] {
        ClientFileRules.kinds(
            suggestions: [ProfessionFileSuggestion(key: "skinExam", title: "Skin exam", details: ""),
                          ProfessionFileSuggestion(key: "exam", title: "Exam again", details: "")],
            title: { $0.capitalized }
        )
    }

    @Test("Exam, report and prescription come first, then her profession's, each once, then Other")
    func order() {
        #expect(kinds().map(\.id) == ["exam", "report", "prescription", "skinExam", "other"])
    }

    @Test("A file needs the file itself and nothing else")
    func canSave() {
        var draft = ClientFileDraft(date: TestClock.now)
        #expect(!ClientFileRules.canSave(draft))
        draft.document = document
        #expect(ClientFileRules.canSave(draft))
    }

    @Test("Her name wins, then the chip's words, never Other; a file she adds is kept at once")
    func naming() throws {
        var draft = ClientFileDraft(date: TestClock.now)
        draft.document = document
        draft.kindID = "skinExam"
        #expect(ClientFileRules.label(for: draft, kinds: kinds()) == "Skin exam")
        draft.kindID = "other"
        #expect(ClientFileRules.label(for: draft, kinds: kinds()) == nil)
        draft.label = "  November blood test "
        #expect(ClientFileRules.label(for: draft, kinds: kinds()) == "November blood test")
        let file = try #require(ClientFileRules.file(
            from: draft, kinds: kinds(), clientID: UUID(), id: UUID(), existing: nil
        ))
        #expect(!file.fromClient && !file.isNew)
        var unnamed = file
        unnamed.label = nil
        #expect(ClientFileRules.displayName(unnamed) == "blood.pdf")
    }
}
