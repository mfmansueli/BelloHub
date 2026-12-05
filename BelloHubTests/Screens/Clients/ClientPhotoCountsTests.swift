//
//  ClientPhotoCountsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientPhotoCounts")
struct ClientPhotoCountsTests {
    @Test("Each visibility is counted once")
    func counts() {
        func photo(_ visibility: PhotoVisibility) -> Photo {
            var photo = makePhoto(clientID: UUID(), recordID: nil, kind: .before)
            photo.visibility = visibility
            return photo
        }
        let photos = [photo(.shareWithClient), photo(.professionalOnly), photo(.professionalOnly), photo(.portfolio)]
        #expect(ClientPhotoCounts.text(photos, locale: Locale(identifier: "en"))
            == "For the client: 1 · Private: 2 · Portfolio: 1")
    }
}
