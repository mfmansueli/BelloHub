//
//  ServicesListRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServicesListRules")
struct ServicesListRulesTests {
    private func makeService(_ name: String, _ category: String, position: Int) -> Service {
        Service(name: name, category: category, durationMinutes: 60, position: position)
    }

    /// Face has four services, Body one, Nails one: three blocks, so they start closed.
    private var services: [Service] {
        ["A", "B", "C", "D"].enumerated().map { makeService($1, "Face", position: $0) }
            + [makeService("Drain", "Body", position: 4), makeService("Gel", "Nails", position: 5)]
    }

    @Test("A closed block shows three services until she opens it or edits")
    func visible() throws {
        let blocks = ServiceCategoryBlocks.blocks(of: services, order: nil)
        let face = try #require(blocks.first)
        #expect(ServicesListRules.visible(face, among: blocks, opened: [], isEditing: false).hidden == 1)
        #expect(ServicesListRules.visible(face, among: blocks, opened: [face.id], isEditing: false).hidden == 0)
        #expect(ServicesListRules.visible(face, among: blocks, opened: [], isEditing: true).hidden == 0)
    }

    @Test("With two blocks or fewer the list is open")
    func twoBlocksOpen() throws {
        let few = services.filter { $0.category != "Nails" }
        let blocks = ServiceCategoryBlocks.blocks(of: few, order: nil)
        let face = try #require(blocks.first)
        #expect(ServicesListRules.visible(face, among: blocks, opened: [], isEditing: false).shown.count == 4)
    }

    @Test("A drag inside a block renumbers every service in block order")
    func moving() throws {
        let blocks = ServiceCategoryBlocks.blocks(of: services, order: ["Body"])
        let face = try #require(blocks.first { $0.categoryName == "Face" })
        let moved = ServicesListRules.moving(services, in: face, from: [3], to: 0, order: ["Body"])
        #expect(moved.map(\.name) == ["Drain", "D", "A", "B", "C", "Gel"])
        #expect(moved.map(\.position) == [0, 1, 2, 3, 4, 5])
    }

    @Test("Blocks follow her category order, with an empty category as its own block")
    func sections() {
        let blocks = ServiceCategoryBlocks.blocks(of: services, order: nil)
        let sections = ServicesListRules.sections(blocks, categories: ["Body", "Hands", "Face", "Nails"])
        #expect(sections.map(\.categoryName) == ["Body", "Hands", "Face", "Nails"])
        #expect(sections[1] == .emptyCategory("Hands"))
        #expect(ServicesListRules.showsTitles(sections))
    }

    @Test("Blocks of no category stay after her categories; one block alone has no title")
    func uncategorized() {
        let loose = [Service(name: "Loose", durationMinutes: 30)]
        let blocks = ServiceCategoryBlocks.blocks(of: loose + [makeService("A", "Face", position: 1)], order: nil)
        let sections = ServicesListRules.sections(blocks, categories: ["Face"])
        #expect(sections.first?.categoryName == "Face")
        #expect(sections.count == 2)
        let single = ServicesListRules.sections(ServiceCategoryBlocks.blocks(of: loose, order: nil), categories: [])
        #expect(!ServicesListRules.showsTitles(single))
    }

    @Test("The add-ons block closes like a block of services, and opens with See all")
    func addOns() {
        let blocks = ServiceCategoryBlocks.blocks(of: services, order: nil)
        let addOns = (0..<5).map {
            AddOn(id: UUID(), name: "\($0)", minutes: 10, priceAmount: nil, isOffered: true, position: $0)
        }
        #expect(ServicesListRules.visibleAddOns(addOns, among: blocks, opened: [], isEditing: false).hidden == 2)
        let opened: Set<String> = [ServicesListRules.addOnsBlockID]
        #expect(ServicesListRules.visibleAddOns(addOns, among: blocks, opened: opened, isEditing: false).hidden == 0)
        let few = ServiceCategoryBlocks.blocks(of: Array(services.prefix(1)), order: nil)
        #expect(ServicesListRules.visibleAddOns(addOns, among: few, opened: [], isEditing: false).hidden == 0)
    }

    @Test("The invitation shows while two or more switched-on services wait for a value")
    func invitation() {
        let waiting = Service(name: "Glow", durationMinutes: 60, priceDisplay: .show)
        let alsoWaiting = Service(name: "Peel", durationMinutes: 60, priceDisplay: .startingFrom)
        let priced = Service(name: "Brows", durationMinutes: 30, priceAmount: 20)
        let off = Service(name: "Old", durationMinutes: 30, priceDisplay: .show, isActive: false)
        #expect(ServicesListRules.showsInvitation([waiting, alsoWaiting]))
        #expect(!ServicesListRules.showsInvitation([waiting, priced, off]))
    }
}
