//
//  AddOnShowsWithTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AddOnShowsWith")
struct AddOnShowsWithTests {
    private let facial = Service(name: "Facial", category: "Face", durationMinutes: 60)
    private let cut = Service(name: "Cut", category: "Hair", durationMinutes: 45)

    private func makeAddOn(services: [UUID]? = nil, categories: [String]? = nil) -> AddOn {
        AddOn(
            id: UUID(), name: "LED", minutes: 15, priceAmount: nil, isOffered: true, position: 0,
            showsWithServiceIDs: services, showsWithCategories: categories
        )
    }

    @Test("With nothing chosen an add-on shows with every service")
    func every() {
        let addOn = makeAddOn()
        #expect(!AddOnShowsWith.isLimited(addOn))
        #expect(AddOnShowsWith.applies(addOn, to: facial) && AddOnShowsWith.applies(addOn, to: cut))
    }

    @Test("A category takes every service in it, ignoring case and accents")
    func category() {
        let addOn = makeAddOn(categories: ["face"])
        #expect(AddOnShowsWith.applies(addOn, to: facial))
        #expect(!AddOnShowsWith.applies(addOn, to: cut))
    }

    @Test("A chosen service shows it too")
    func service() {
        let addOn = makeAddOn(services: [cut.id], categories: ["Face"])
        #expect(AddOnShowsWith.offered([addOn], with: cut).count == 1)
        #expect(AddOnShowsWith.offered([makeAddOn(categories: ["Face"])], with: cut).isEmpty)
        #expect(AddOnShowsWith.offered([makeAddOn(categories: ["Face"])], with: nil).count == 1)
    }

    @Test("An add-on saved before decodes as shown with every service")
    func oldJSON() throws {
        let json = #"{"id":"\#(UUID().uuidString)","name":"LED","minutes":15,"isOffered":true,"position":0}"#
        let addOn = try JSONDecoder().decode(AddOn.self, from: Data(json.utf8))
        #expect(!AddOnShowsWith.isLimited(addOn))
    }
}
