//
//  FormRequestLimitsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormRequestLimits")
struct FormRequestLimitsTests {
    private func photos(_ count: Int, id: Int = 1) -> CustomFormQuestion {
        CustomFormQuestion(id: makeID(id), text: "Face", kind: .photoRequest, photo: FormPhotoRequest(count: count))
    }

    private func files(_ count: Int, id: Int = 2) -> CustomFormQuestion {
        CustomFormQuestion(id: makeID(id), text: "Exams", kind: .fileRequest, file: FormFileRequest(count: count))
    }

    @Test("A request offers its kind's range: 1 to 6 photos, 1 to 3 files; a question none")
    func ranges() {
        #expect(FormRequestLimits.counts(for: .photoRequest, in: []) == 1...6)
        #expect(FormRequestLimits.counts(for: .fileRequest, in: []) == 1...3)
        #expect(FormRequestLimits.counts(for: .text, in: []) == nil)
    }

    @Test("The rest of the form caps the count at 20 items in all, the request itself not counted")
    func capped() {
        let form = [photos(6, id: 1), photos(6, id: 3), photos(6, id: 5)]
        #expect(FormRequestLimits.counts(for: .photoRequest, in: form) == 1...2)
        #expect(FormRequestLimits.counts(for: .fileRequest, in: form) == 1...2)
        #expect(FormRequestLimits.counts(for: .photoRequest, in: form, editing: makeID(3)) == 1...6)
        let full = form + [files(2)]
        #expect(FormRequestLimits.counts(for: .photoRequest, in: full) == nil)
        #expect(!FormRequestLimits.canAdd(.photoRequest, to: full))
        #expect(!FormRequestLimits.canAdd(.fileRequest, to: full))
        #expect(FormRequestLimits.canAdd(.photoRequest, to: form))
    }

    @Test("A new photo request is one Before photo with tips, required; a new file request one file, optional")
    func newRequests() throws {
        let photo = try #require(FormRequestLimits.newRequest(.photoRequest, in: []))
        #expect(photo.photo == FormPhotoRequest(purpose: .before, count: 1, showsTips: true) && photo.isRequired)
        let file = try #require(FormRequestLimits.newRequest(.fileRequest, in: []))
        #expect(file.file == FormFileRequest(count: 1) && !file.isRequired && file.photo == nil)
        #expect(FormRequestLimits.newRequest(.text, in: []) == nil)
        let full = [photos(6), photos(6, id: 3), photos(6, id: 5), files(2)]
        #expect(FormRequestLimits.newRequest(.photoRequest, in: full) == nil)
    }

    @Test("A preset fills the words and its count, within what the form still allows")
    func preset() {
        let preset = ProfessionPhotoPreset(key: "face", title: "Your face", details: "", count: 3)
        let request = photos(1, id: 9)
        let alone = FormRequestLimits.applying(preset, to: request, in: [request])
        #expect(alone.text == "Your face" && alone.photo?.count == 3)
        let crowded = FormRequestLimits.applying(
            preset, to: request, in: [request, photos(6, id: 1), photos(6, id: 3), photos(6, id: 5)]
        )
        #expect(crowded.photo?.count == 2)
        let file = FormRequestLimits.applying(
            ProfessionFileSuggestion(key: "exams", title: "Recent exams", details: ""), to: files(1)
        )
        #expect(file.text == "Recent exams")
    }

    @Test("A preset's details become how to take the photos (D199), replacing what was there; a blank one clears it")
    func presetDetails() {
        var request = photos(1, id: 9)
        request.photo?.details = "Old words"
        let preset = ProfessionPhotoPreset(
            key: "face", title: "Your face", details: " From the front, in daylight ", count: 1
        )
        let applied = FormRequestLimits.applying(preset, to: request, in: [request])
        #expect(applied.photo?.details == "From the front, in daylight")
        let blank = ProfessionPhotoPreset(key: "hands", title: "Your hands", details: "", count: 1)
        #expect(FormRequestLimits.applying(blank, to: request, in: [request]).photo?.details == nil)
    }

    @Test("Suggestions of several professions show each once, in order; waxing alone has no photo preset")
    func suggestions() {
        let face = ProfessionPhotoPreset(key: "face", title: "Face", details: "", count: 3)
        let hair = ProfessionPhotoPreset(key: "hair", title: "Hair", details: "", count: 2)
        #expect(FormRequestLimits.merged([[face, hair], [hair]]).map(\.key) == ["face", "hair"])
        #expect(FormRequestSuggestions(professions: [], catalog: nil) == FormRequestSuggestions())
    }
}
