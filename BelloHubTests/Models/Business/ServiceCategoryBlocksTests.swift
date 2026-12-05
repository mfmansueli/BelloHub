//
//  ServiceCategoryBlocksTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceCategoryBlocks")
struct ServiceCategoryBlocksTests {
    private func makeService(
        _ name: String, _ category: String, position: Int, price: Decimal? = nil, display: PriceDisplay = .show,
        kind: ServiceKind? = nil
    ) -> Service {
        Service(name: name, category: category, durationMinutes: 30, priceAmount: price, priceDisplay: display,
                position: position, kind: kind)
    }

    private func names(_ blocks: [ServiceCategoryBlock]) -> [String] {
        blocks.map { $0.categoryName ?? $0.id }
    }

    @Test("The 2-category rule: none, one or two blocks stay open; three start closed", arguments: [
        (0, false, false), (1, false, false), (2, false, true), (3, true, true)
    ])
    func openOrClosed(categories: Int, closed: Bool, titles: Bool) {
        let services = (0..<categories).map { makeService("Service \($0)", "Category \($0)", position: $0) }
        let blocks = ServiceCategoryBlocks.blocks(of: services, order: nil)
        #expect(blocks.count == categories)
        #expect(ServiceCategoryBlocks.startsClosed(blocks) == closed)
        #expect(ServiceCategoryBlocks.showsTitles(blocks) == titles)
    }

    @Test("Blocks follow her order; a category she did not order goes after, in first-seen order")
    func order() {
        let services = [
            makeService("Waxing", "Hair removal", position: 0), makeService("Facial", "Face", position: 1),
            makeService("Scrub", "Body", position: 2), makeService("Peel", "face", position: 3)
        ]
        let blocks = ServiceCategoryBlocks.blocks(of: services, order: ["Body", "Nails", "FACE"])
        #expect(names(blocks) == ["Body", "Face", "Hair removal"])
        #expect(blocks[1].services.map(\.name) == ["Facial", "Peel"])
        #expect(names(ServiceCategoryBlocks.blocks(of: services, order: nil)) == ["Hair removal", "Face", "Body"])
    }

    @Test("Services with no category come after the named ones, and packages last, only when one exists")
    func uncategorizedAndPackages() {
        let plain = [makeService("Facial", "Face", position: 0), makeService("Consult", " ", position: 1)]
        #expect(names(ServiceCategoryBlocks.blocks(of: plain, order: nil)) == ["Face", "uncategorized"])
        let withPackage = plain + [makeService("10 drainages", "Face", position: 2, kind: .package)]
        let blocks = ServiceCategoryBlocks.blocks(of: withPackage, order: nil)
        #expect(names(blocks) == ["Face", "uncategorized", "packages"])
        #expect(blocks[0].services.map(\.name) == ["Facial"])
        #expect(ServiceCategoryBlocks.startsClosed(blocks))
    }

    @Test("A closed block shows three and counts the rest; an open one shows all")
    func seeMore() {
        let services = (0..<5).map { makeService("Service \($0)", "Face", position: $0) }
        let block = ServiceCategoryBlocks.blocks(of: services, order: nil)[0]
        let closed = ServiceCategoryBlocks.visible(block, isOpen: false)
        #expect(closed.shown.count == 3)
        #expect(closed.hidden == 2)
        #expect(ServiceCategoryBlocks.visible(block, isOpen: true).hidden == 0)
    }

    @Test("A block's lowest price counts what shows, including a from price of an option")
    func lowestPrice() {
        var laser = makeService("Laser", "Hair removal", position: 0, price: 500)
        laser.options = [ServiceOption(name: "Underarm", minutes: 10, priceAmount: 30)]
        let services = [
            laser, makeService("Waxing", "Hair removal", position: 1, price: 45),
            makeService("Secret", "Hair removal", position: 2, price: 5, display: .hide),
            makeService("Ask", "Hair removal", position: 3, price: 1, display: .onRequest)
        ]
        let block = ServiceCategoryBlocks.blocks(of: services, order: nil)[0]
        #expect(ServiceCategoryBlocks.lowestPrice(of: block) == 30)
        let unpriced = ServiceCategoryBlocks.blocks(of: [makeService("Facial", "Face", position: 0)], order: nil)[0]
        #expect(ServiceCategoryBlocks.lowestPrice(of: unpriced) == nil)
    }

    @Test("Category names compare ignoring case, accents and extra spaces")
    func key() {
        #expect(ServiceCategoryBlocks.key("  Depilação   a laser ") == ServiceCategoryBlocks.key("depilacao a LASER"))
        #expect(ServiceCategoryRules.key("Rosto") == ServiceCategoryBlocks.key("rosto"))
    }
}
