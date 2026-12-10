//
//  CategoryOrderRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CategoryOrderRules")
struct CategoryOrderRulesTests {
    private func makeService(_ name: String, _ category: String, position: Int) -> Service {
        Service(name: name, category: category, durationMinutes: 60, position: position)
    }

    private var services: [Service] {
        [makeService("Glow", "Face", position: 0), makeService("Drain", "Body", position: 1),
         makeService("Wax", "face", position: 2)]
    }

    @Test("Without an order, categories follow first-seen order")
    func firstSeen() {
        #expect(CategoryOrderRules.names(of: services, order: nil) == ["Face", "Body"])
    }

    @Test("Her order comes first, an empty category keeps its place, unlisted ones follow")
    func ordered() {
        let names = CategoryOrderRules.names(of: services, order: ["Waxing", "body"])
        #expect(names == ["Waxing", "Body", "Face"])
    }

    @Test("Packages have no category of their own")
    func packagesLeftOut() {
        var package = makeService("Glow", "Packs", position: 3)
        package.kind = .package
        #expect(CategoryOrderRules.names(of: services + [package], order: nil) == ["Face", "Body"])
    }

    @Test("Adding a name goes last and refuses an empty or existing one")
    func adding() {
        #expect(CategoryOrderRules.adding("  Nails ", to: ["Face"]) == ["Face", "Nails"])
        #expect(CategoryOrderRules.adding("FACE", to: ["Face"]) == nil)
        #expect(CategoryOrderRules.adding(" ", to: ["Face"]) == nil)
    }

    @Test("Moving, renaming and removing")
    func changes() {
        #expect(CategoryOrderRules.moving("c", by: -1, in: ["A", "B", "C"]) == ["A", "C", "B"])
        #expect(CategoryOrderRules.moving("A", by: 1, in: ["A", "B", "C"]) == ["B", "A", "C"])
        #expect(CategoryOrderRules.renaming("B", to: "Body", in: ["A", "B"]) == ["A", "Body"])
        #expect(CategoryOrderRules.renaming("B", to: "a", in: ["A", "B"]) == ["A"])
        #expect(CategoryOrderRules.removing("b", from: ["A", "B"]) == ["A"])
    }

    @Test("The block menu cannot move the first category up, the last down, or one she does not have")
    func movingAtTheEnds() {
        #expect(CategoryOrderRules.moving("A", by: -1, in: ["A", "B"]) == nil)
        #expect(CategoryOrderRules.moving("B", by: 1, in: ["A", "B"]) == nil)
        #expect(CategoryOrderRules.moving("Nails", by: 1, in: ["A", "B"]) == nil)
        #expect(CategoryOrderRules.moving("A", by: 0, in: ["A", "B"]) == nil)
    }
}
