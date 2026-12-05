//
//  PhotoPostDatesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The day of each photo on the post (D143q). The preview, the shared picture and the saved one are all made from
/// `page`, so what it carries is what every one of them shows.
@MainActor
@Suite("PhotoPostViewModel, dates")
struct PhotoPostDatesTests {
    private let locale = Locale(identifier: "en")

    private func makeModel(takenAt: [Date], sessionNumbers: [Int] = []) async throws -> PhotoPostViewModel {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let photos = takenAt.enumerated().map { index, date in
            makePhoto(
                clientID: client.id, recordID: UUID(), takenAt: date,
                kind: index == 0 ? .before : index == takenAt.count - 1 ? .after : .progress
            )
        }
        for photo in photos {
            let image = PostFixtures.jpeg()
            try await world.repository.save(photo, data: PhotoData(image: image, thumbnail: image))
        }
        let model = PhotoPostViewModel(
            request: PhotoPostRequest(
                clientID: client.id, procedure: "Facial", photos: photos,
                sessionNumbers: Dictionary(uniqueKeysWithValues: zip(photos.map(\.id), sessionNumbers))
            ),
            vault: world.vault, profile: world.profile,
            tools: PhotoPostTools(renderer: FakePostRenderer(), permission: FakePostPermissionStore()),
            toasts: ToastService()
        )
        await model.loadAsync()
        return model
    }

    @Test("Each photo carries the day it was taken where she works, with the year, in the post's language")
    func dates() async throws {
        // 01:30 in UTC on the 13th is still the 12th in São Paulo.
        let days = [TestClock.date("2026-08-13 01:30", zone: "UTC"), TestClock.date("2027-01-02 10:00")]
        let model = try await makeModel(takenAt: days)
        #expect(model.page(0, in: locale).pictures.map(\.date) == ["Aug 12, 2026", "Jan 2, 2027"])
        for localization in AppLocalization.allCases {
            let expected = Formatters(
                locale: localization.locale, timeZone: TestClock.saoPaulo, currencyCode: "BRL"
            )
            #expect(
                model.page(0, in: localization.locale).pictures.map(\.date) == days.map { expected.shortDate($0) }
            )
        }
    }

    @Test("A session carries its number and its day")
    func sessions() async throws {
        let model = try await makeModel(
            takenAt: [-90, -60, -30, -1].map { TestClock.days($0) }, sessionNumbers: [1, 3, 4, 6]
        )
        model.choose(PostTemplate.progress)
        let pictures = model.page(0, in: locale).pictures
        #expect(pictures.map(\.label) == ["Session 1", "Session 3", "Session 4", "Session 6"])
        #expect(Set(pictures.map(\.date)).count == 4 && pictures.allSatisfy { $0.date != nil })
    }

    @Test("The switch takes the dates off every template and both pictures of a carousel, and the words stay")
    func datesOff() async throws {
        let model = try await makeModel(takenAt: [-90, -60, -30, -1].map { TestClock.days($0) })
        for template in PostTemplate.allCases {
            model.choose(template)
            for isOn in [true, false] {
                model.showsDates = isOn
                for page in 0..<model.pageCount {
                    let pictures = model.page(page, in: locale).pictures
                    #expect(!pictures.isEmpty && pictures.allSatisfy { ($0.date != nil) == isOn })
                    #expect(pictures.allSatisfy { !$0.label.isEmpty })
                }
            }
        }
    }

    @Test("Turned off in one post, the dates are on again in the next, as the card's other switches")
    func nextPost() async throws {
        let days = [-2, -1].map { TestClock.days($0) }
        let first = try await makeModel(takenAt: days)
        first.showsDates = false
        first.showsMark = false
        let second = try await makeModel(takenAt: days)
        #expect(second.showsDates && second.showsMark)
    }
}
