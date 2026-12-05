//
//  ServiceCategoryBlocks.swift
//  BelloHub
//

import Foundation

/// Her services grouped into blocks by category, the same in the app and on the booking page (D182). One owner for:
/// the order of the blocks, whether they start open or closed, a block's lowest price and where packages go.
///
/// A category is only a word on its services. Two words name the same category ignoring case, accents and extra spaces
/// (`key(_:)`). The blocks follow her `categoryOrder`; a category missing from it goes after the listed ones, in the
/// order it first appears among the services (by `position`). Services with no category come after every named
/// block, and packages (D184) go last, in a block of their own that exists only when there is a package. Pure.
enum ServiceCategoryBlocks {
    /// Up to this many blocks the list is always open; with more, the blocks start closed.
    static let openLimit = 2
    /// A closed block shows this many services, then "See more".
    static let closedPreviewCount = 3

    /// The form two category names are compared by: spaces cleaned, then without case or accents.
    static func key(_ name: String) -> String {
        name.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// The blocks of `services`, in order. No services, no blocks.
    static func blocks(of services: [Service], order: [String]?) -> [ServiceCategoryBlock] {
        let sorted = services.sorted { ($0.position, $0.name) < ($1.position, $1.name) }
        let packages = sorted.filter { $0.kind == .package }
        let plain = sorted.filter { $0.kind != .package }
        var blocks = orderedCategories(of: plain, order: order).map { name in
            ServiceCategoryBlock(kind: .category(name), services: plain.filter { key($0.category) == key(name) })
        }
        let uncategorized = plain.filter { key($0.category).isEmpty }
        if !uncategorized.isEmpty {
            blocks.append(ServiceCategoryBlock(kind: .uncategorized, services: uncategorized))
        }
        if !packages.isEmpty { blocks.append(ServiceCategoryBlock(kind: .packages, services: packages)) }
        return blocks
    }

    /// Her category names in block order, each once, spelled as first seen among the services. A name in `order`
    /// that no service uses is left out: a category exists only on its services.
    static func orderedCategories(of services: [Service], order: [String]?) -> [String] {
        var seen: [String: String] = [:]
        var firstSeen: [String] = []
        for service in services.sorted(by: { ($0.position, $0.name) < ($1.position, $1.name) }) {
            let wanted = key(service.category)
            guard !wanted.isEmpty, seen[wanted] == nil else { continue }
            seen[wanted] = service.category.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            firstSeen.append(wanted)
        }
        var keys: [String] = []
        for name in order ?? [] where seen[key(name)] != nil && !keys.contains(key(name)) {
            keys.append(key(name))
        }
        keys += firstSeen.filter { !keys.contains($0) }
        return keys.compactMap { seen[$0] }
    }

    /// Whether the blocks start closed: more than `openLimit` of them (the packages block counts).
    static func startsClosed(_ blocks: [ServiceCategoryBlock]) -> Bool {
        blocks.count > openLimit
    }

    /// Whether each block shows its title: only when there is more than one block.
    static func showsTitles(_ blocks: [ServiceCategoryBlock]) -> Bool {
        blocks.count > 1
    }

    /// The services a block shows, and how many wait behind "See more". An open block shows them all.
    static func visible(_ block: ServiceCategoryBlock, isOpen: Bool) -> (shown: [Service], hidden: Int) {
        guard !isOpen, block.services.count > closedPreviewCount else { return (block.services, 0) }
        return (Array(block.services.prefix(closedPreviewCount)), block.services.count - closedPreviewCount)
    }

    /// The lowest price a client sees in a block: each service's own price, or its "from" price with options. A price
    /// she hides or gives on request does not count. Nil when no price shows.
    static func lowestPrice(of block: ServiceCategoryBlock) -> Decimal? {
        block.services.compactMap { service -> Decimal? in
            switch ServiceOptionRules.priceLabel(service) {
            case .exact(let amount), .startingFrom(let amount): amount
            case .hidden, .onRequest: nil
            }
        }.min()
    }
}
