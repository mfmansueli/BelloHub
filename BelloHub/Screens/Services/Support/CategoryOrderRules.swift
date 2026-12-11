//
//  CategoryOrderRules.swift
//  BelloHub
//

import Foundation

/// Her categories and her `categoryOrder` (D182, D262): the names the Services list arranges with each block's "···"
/// menu and the editor's category list. The blocks of the Services list and the booking page come from
/// `ServiceCategoryBlocks`, which leaves out a category no service uses yet; these names keep such a category in its
/// place, so one she just made waits for its first service as an empty block (L12). Every name is compared by
/// `ServiceCategoryBlocks.key`. Pure: `ServicesViewModel` stores what these return.
enum CategoryOrderRules {
    /// Her categories in order: the ones in `order` first (spelled as her services spell them, an empty one as she
    /// typed it), then the ones only her services name, in first-seen order. Packages have no category of their own.
    static func names(of services: [Service], order: [String]?) -> [String] {
        let used = ServiceCategoryBlocks.orderedCategories(of: services.filter { !$0.isPackage }, order: order)
        var names: [String] = []
        for name in order ?? [] {
            let key = ServiceCategoryBlocks.key(name)
            guard !key.isEmpty, !names.contains(where: { ServiceCategoryBlocks.key($0) == key }) else { continue }
            names.append(used.first { ServiceCategoryBlocks.key($0) == key } ?? OnboardingRules.cleaned(name))
        }
        return names + used.filter { name in
            !names.contains { ServiceCategoryBlocks.key($0) == ServiceCategoryBlocks.key(name) }
        }
    }

    /// `names` with a new category at the end; nil when the name is empty or one of them already.
    static func adding(_ raw: String, to names: [String]) -> [String]? {
        let name = OnboardingRules.cleaned(raw)
        let key = ServiceCategoryBlocks.key(name)
        guard !key.isEmpty, !names.contains(where: { ServiceCategoryBlocks.key($0) == key }) else { return nil }
        return names + [name]
    }

    /// `names` after `category` became `newName`. A name that joins another category keeps that one's place.
    static func renaming(_ category: String, to newName: String, in names: [String]) -> [String] {
        let joins = names.contains {
            ServiceCategoryBlocks.key($0) == ServiceCategoryBlocks.key(newName)
                && ServiceCategoryBlocks.key($0) != ServiceCategoryBlocks.key(category)
        }
        if joins { return removing(category, from: names) }
        return names.map { ServiceCategoryBlocks.key($0) == ServiceCategoryBlocks.key(category) ? newName : $0 }
    }

    /// `names` after the "···" menu moved `category` one place (`offset` -1 up, +1 down, L10); nil when it cannot go
    /// there (already first or last, or not one of them), so the menu greys that step out.
    static func moving(_ category: String, by offset: Int, in names: [String]) -> [String]? {
        let key = ServiceCategoryBlocks.key(category)
        guard let index = names.firstIndex(where: { ServiceCategoryBlocks.key($0) == key }) else { return nil }
        let target = index + offset
        guard offset != 0, names.indices.contains(target) else { return nil }
        var moved = names
        moved.swapAt(index, target)
        return moved
    }

    static func removing(_ category: String, from names: [String]) -> [String] {
        names.filter { ServiceCategoryBlocks.key($0) != ServiceCategoryBlocks.key(category) }
    }
}
