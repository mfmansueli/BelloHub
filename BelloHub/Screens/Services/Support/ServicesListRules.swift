//
//  ServicesListRules.swift
//  BelloHub
//

import Foundation

/// The rules of the Services list that have no UI (D182): which services a block shows and a drag inside a block.
/// The blocks themselves, their order and the two-category rule belong to `ServiceCategoryBlocks`. Pure.
enum ServicesListRules {
    /// What a block shows: every service while it is open (always while she reorders), otherwise the first few and
    /// how many wait behind "See all".
    static func visible(
        _ block: ServiceCategoryBlock, among blocks: [ServiceCategoryBlock], opened: Set<String>, isEditing: Bool
    ) -> (shown: [Service], hidden: Int) {
        let isOpen = isEditing || !ServiceCategoryBlocks.startsClosed(blocks) || opened.contains(block.id)
        return ServiceCategoryBlocks.visible(block, isOpen: isOpen)
    }

    /// Every service after a drag inside `block`, numbered again in block order, so the list, the page and the
    /// choosers all read the new order. `source` and `destination` follow `onMove` over the block's services.
    static func moving(
        _ services: [Service], in block: ServiceCategoryBlock, from source: IndexSet, to destination: Int,
        order: [String]?
    ) -> [Service] {
        let blocks = ServiceCategoryBlocks.blocks(of: services, order: order)
        let flat = blocks.flatMap { current in
            current.id == block.id
                ? current.services.movingElements(at: source, to: destination) : current.services
        }
        return PositionRules.renumbered(flat)
    }
}
