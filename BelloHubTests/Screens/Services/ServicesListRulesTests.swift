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
}
