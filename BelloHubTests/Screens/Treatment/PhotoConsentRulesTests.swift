//
//  PhotoConsentRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhotoConsentRules")
struct PhotoConsentRulesTests {
    private func consent(_ kind: ConsentKind, daysAgo: Int, isSigned: Bool = true) -> ConsentRecord {
        ConsentRecord(
            id: UUID(), clientID: UUID(), kind: kind, isSigned: isSigned, signedAt: TestClock.days(-daysAgo),
            createdAt: TestClock.days(-daysAgo)
        )
    }

    private func photo(_ kind: PhotoKind, daysAgo: Int) -> Photo {
        Photo(
            id: UUID(), clientID: UUID(), recordID: nil, takenAt: TestClock.days(-daysAgo), kind: kind,
            visibility: .professionalOnly
        )
    }

    @Test("Only a signed photo consent counts, and the latest one wins")
    func latestPhotoConsent() {
        let consents = [consent(.treatment, daysAgo: 1), consent(.photos, daysAgo: 30), consent(.photos, daysAgo: 5)]
        #expect(PhotoConsentRules.latestPhotoConsent(consents)?.signedAt == TestClock.days(-5))
        #expect(PhotoConsentRules.latestPhotoConsent([consent(.treatment, daysAgo: 1)]) == nil)
        #expect(PhotoConsentRules.latestPhotoConsent([consent(.photos, daysAgo: 1, isSigned: false)]) == nil,
                "a photo consent she has not marked signed does not count as signed (D55)")
    }

    @Test("An unknown visibility is read as Only me, never as something wider (D143m)")
    func unknownVisibility() throws {
        #expect(PhotoVisibility.fallback == .professionalOnly)
        let read = try JSONDecoder().decode([PhotoVisibility].self, from: Data(#"["everyone", "portfolio"]"#.utf8))
        #expect(read == [.professionalOnly, .portfolio])
    }

    @Test("The pair is the latest before and the latest after")
    func pair() {
        let early = photo(.before, daysAgo: 10)
        let late = photo(.before, daysAgo: 2)
        let after = photo(.after, daysAgo: 1)
        let found = PhotoConsentRules.pair([early, late, after, photo(.progress, daysAgo: 0)])
        #expect(found.before?.id == late.id && found.after?.id == after.id)
    }
}
