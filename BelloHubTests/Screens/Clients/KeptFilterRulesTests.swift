//
//  KeptFilterRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("KeptFilterRules")
struct KeptFilterRulesTests {
    private func consents(_ count: Int) -> [ClientDocument] {
        (0..<count).map { ClientDocument.consent(makeConsentRecord(daysAgo: $0 + 1)) }
    }

    private func makeFile(daysAgo: Int = 2) -> ClientFile {
        ClientFile(
            clientID: UUID(), createdAt: TestClock.days(-daysAgo),
            document: ConsentDocument(kind: .file, fileName: "exam.pdf", contentType: "com.adobe.pdf", data: Data([1]))
        )
    }

    @Test("Five documents or fewer never show the filter")
    func hiddenAtFive() {
        let kept = consents(4) + [.file(makeFile())]
        #expect(!KeptFilterRules.showsFilter(kept))
    }

    @Test("More than five of one kind leave nothing to filter")
    func oneKind() {
        #expect(!KeptFilterRules.showsFilter(consents(8)))
    }

    @Test("More than five of two kinds show the filter with only the kinds she has, in the menu's order")
    func kindsShown() {
        let kept = [ClientDocument.file(makeFile())] + consents(5)
        #expect(KeptFilterRules.showsFilter(kept))
        #expect(KeptFilterRules.kinds(in: kept) == [.consent, .file])
    }

    @Test("A kind filters to its documents; a kind she no longer has, or a hidden filter, shows everything")
    func filtering() {
        let file = ClientDocument.file(makeFile())
        let kept = [file] + consents(5)
        #expect(KeptFilterRules.filtered(kept, by: .file) == [file])
        #expect(KeptFilterRules.filtered(kept, by: .patchTest) == kept)
        #expect(KeptFilterRules.effective(.file, in: consents(3) + [file]) == nil)
        #expect(KeptFilterRules.filtered(kept, by: nil) == kept)
    }
}
