//
//  ServicesListSection.swift
//  BelloHub
//

import Foundation

/// One block of the Services list (D262): a block of services (a category, no category, or the packages), or a
/// category she made that has no service yet (L12), which stays in view with "Add service".
enum ServicesListSection: Identifiable, Hashable, Sendable {
    case block(ServiceCategoryBlock)
    case emptyCategory(String)

    var id: String {
        switch self {
        case .block(let block): block.id
        case .emptyCategory(let name): "category." + ServiceCategoryBlocks.key(name)
        }
    }

    /// The category the block's "···" menu arranges; nil for no category and the packages.
    var categoryName: String? {
        switch self {
        case .block(let block): block.categoryName
        case .emptyCategory(let name): name
        }
    }
}
