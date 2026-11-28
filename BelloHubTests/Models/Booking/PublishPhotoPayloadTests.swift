//
//  PublishPhotoPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PublishPayloads: her photo on the page")
struct PublishPhotoPayloadTests {
    private let now = TestClock.now
    private let jpeg = Data([0xFF, 0xD8, 0xFF, 0xE0, 0x01, 0x02, 0x03])

    private func inputs(photo: Data?, showsPhoto: Bool = true) -> PublishInputs {
        var page = BookingPageSettings.standard
        page.showsPhoto = showsPhoto
        var inputs = makePublishInputs(page: page)
        inputs.ownPhotoJPEG = photo
        return inputs
    }

    @Test("Her own photo travels as a JPEG data URI while 'Show my photo' is on")
    func published() {
        let photo = PublishPayloads.profile(inputs(photo: jpeg), now: now).profile.photo
        #expect(photo == "data:image/jpeg;base64," + jpeg.base64EncodedString())
    }

    @Test("Off, or with no photo, the page carries none, so a photo published before is removed")
    func notPublished() {
        #expect(PublishPayloads.profile(inputs(photo: jpeg, showsPhoto: false), now: now).profile.photo == nil)
        #expect(PublishPayloads.profile(inputs(photo: nil), now: now).profile.photo == nil)
        #expect(PublishPayloads.offlineProfile(inputs(photo: nil), now: now).profile.photo == nil)
    }

    @Test("A photo too large for the server's 165,000 characters is not sent, rather than the page being refused")
    func limit() throws {
        let fits = Data(repeating: 0xAB, count: PagePhoto.maxBytes)
        let uri = try #require(PagePhoto.dataURI(fits))
        #expect(uri.count <= 165_000)
        #expect(PagePhoto.dataURI(Data(repeating: 0xAB, count: PagePhoto.maxBytes + 1)) == nil)
        #expect(PagePhoto.dataURI(Data()) == nil)
    }

    @Test("A photo change publishes a different page; the same photo publishes nothing new")
    func changeIsAChange() {
        let first = PublishPayloads.profile(inputs(photo: jpeg), now: now)
        let same = PublishPayloads.profile(inputs(photo: jpeg), now: now)
        let other = PublishPayloads.profile(inputs(photo: jpeg + Data([0x09])), now: now)
        #expect(first == same)
        #expect(first != other)
    }

    @Test("'Show my photo' is on by default, and settings saved before it existed read as on")
    func defaultOn() throws {
        #expect(BookingPageSettings.standard.showsPhoto)
        let old = Data(#"{"acceptingBookings":true,"confirmNewClients":false,"maxGuests":1}"#.utf8)
        let decoded = try JSONDecoder().decode(BookingPageSettings.self, from: old)
        #expect(decoded.showsPhoto)
        #expect(decoded.maxGuests == 1)
        var off = BookingPageSettings.standard
        off.showsPhoto = false
        let roundTrip = try JSONDecoder().decode(BookingPageSettings.self, from: JSONEncoder().encode(off))
        #expect(roundTrip == off)
    }
}
