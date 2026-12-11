//
//  ServicesListRules.swift
//  BelloHub
//

import Foundation

/// The rules of the Services list that have no UI (D182, D262): which blocks it shows and in what order (empty
/// categories included), which services and add-ons a block shows, the first-time invitation and a drag inside a block.
/// The service blocks themselves, their order and the two-category rule belong to `ServiceCategoryBlocks`. Pure.
enum ServicesListRules {
    /// The list's blocks in her category order: each category with its services, or as an empty block when she made it
    /// and has no service in it yet (L12); then no category and the packages, as `ServiceCategoryBlocks` ends them.
    static func sections(_ blocks: [ServiceCategoryBlock], categories: [String]) -> [ServicesListSection] {
        var placed: Set<String> = []
        var sections: [ServicesListSection] = []
        for name in categories {
            let key = ServiceCategoryBlocks.key(name)
            if let block = blocks.first(where: { $0.categoryName.map(ServiceCategoryBlocks.key) == key }) {
                sections.append(.block(block))
                placed.insert(block.id)
            } else {
                sections.append(.emptyCategory(name))
            }
        }
        return sections + blocks.filter { !placed.contains($0.id) }.map(ServicesListSection.block)
    }

    /// Whether the blocks show their titles (D181): with more than one block, an empty category counting as one (it
    /// needs its title to say which category it is).
    static func showsTitles(_ sections: [ServicesListSection]) -> Bool {
        sections.count > 1
    }

    /// What a block shows: every service while it is open (always while she reorders), otherwise the first few and
    /// how many wait behind "See all".
    static func visible(
        _ block: ServiceCategoryBlock, among blocks: [ServiceCategoryBlock], opened: Set<String>, isEditing: Bool
    ) -> (shown: [Service], hidden: Int) {
        let isOpen = isEditing || !ServiceCategoryBlocks.startsClosed(blocks) || opened.contains(block.id)
        return ServiceCategoryBlocks.visible(block, isOpen: isOpen)
    }

    /// The id "See all" opens the Add-ons block with.
    static let addOnsBlockID = "addOns"

    /// What the Add-ons block shows (L12): the same rule as a block of services. It does not count towards the
    /// blocks that close the list, because her page has no Add-ons block.
    static func visibleAddOns(
        _ addOns: [AddOn], among blocks: [ServiceCategoryBlock], opened: Set<String>, isEditing: Bool
    ) -> (shown: [AddOn], hidden: Int) {
        let isOpen = isEditing || !ServiceCategoryBlocks.startsClosed(blocks) || opened.contains(addOnsBlockID)
        guard !isOpen, addOns.count > ServiceCategoryBlocks.closedPreviewCount else { return (addOns, 0) }
        let shown = Array(addOns.prefix(ServiceCategoryBlocks.closedPreviewCount))
        return (shown, addOns.count - shown.count)
    }

    /// The invitation on top of the list (L3): several switched-on services still wait for their value, which is how
    /// the list looks right after setup (D259). One service without a value is said by its row's chip alone.
    static func showsInvitation(_ services: [Service]) -> Bool {
        ServiceValue.waiting(services).count >= 2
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
