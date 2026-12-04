//
//  ClientPhotoLinkTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientPhotoLink")
struct ClientPhotoLinkTests {
    @Test("A client with a photo: her booking page link says f=1")
    func bookingPage() {
        #expect(ClientPhotoLink.marked("https://bellohub.app/maria", clientHasPhoto: true)
            == "https://bellohub.app/maria?f=1")
    }

    @Test("Her own link, also on its check-in or form page, keeps its path and gets f=1")
    func ownLink() {
        #expect(ClientPhotoLink.marked("https://bellohub.app/m/tok123/checkin", clientHasPhoto: true)
            == "https://bellohub.app/m/tok123/checkin?f=1")
    }

    @Test("A link that already has a query gets f=1 added, never twice")
    func existingQuery() {
        #expect(ClientPhotoLink.marked("https://bellohub.app/maria?h=abc", clientHasPhoto: true)
            == "https://bellohub.app/maria?h=abc&f=1")
        #expect(ClientPhotoLink.marked("https://bellohub.app/maria?f=1", clientHasPhoto: true)
            == "https://bellohub.app/maria?f=1")
    }

    @Test("A client with no photo, no link, or something that is not a web address: unchanged")
    func unchanged() {
        #expect(ClientPhotoLink.marked("https://bellohub.app/maria", clientHasPhoto: false)
            == "https://bellohub.app/maria")
        #expect(ClientPhotoLink.marked(nil, clientHasPhoto: true) == nil)
        #expect(ClientPhotoLink.marked("bellohub.app/maria", clientHasPhoto: true) == "bellohub.app/maria")
    }
}
