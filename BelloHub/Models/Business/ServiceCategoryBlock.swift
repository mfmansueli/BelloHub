//
//  ServiceCategoryBlock.swift
//  BelloHub
//

import Foundation

/// One block of her services on the Services list and the booking page (D182). `ServiceCategoryBlocks` makes them.
struct ServiceCategoryBlock: Identifiable, Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        /// Her category, spelled as she wrote it first.
        case category(String)
        /// Services with no category.
        case uncategorized
        /// Every package, whatever its category.
        case packages
    }

    let kind: Kind
    /// In her order (`position`, then name).
    let services: [Service]

    var id: String {
        switch kind {
        case .category(let name): "category." + ServiceCategoryBlocks.key(name)
        case .uncategorized: "uncategorized"
        case .packages: "packages"
        }
    }

    /// Her category name; nil for the uncategorized and packages blocks, which the screen names itself.
    var categoryName: String? {
        if case .category(let name) = kind { return name }
        return nil
    }
}
