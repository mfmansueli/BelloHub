//
//  ServicesViewModel+Categories.swift
//  BelloHub
//

import Foundation

/// The Categories screen (D182): her categories in her order, add, reorder, rename and delete. The writes themselves
/// live in `ServicesViewModel`, next to the state they change.
extension ServicesViewModel {
    /// Her categories in her order, one she made with no service yet included: the rows of the Categories screen.
    var categories: [String] { CategoryOrderRules.names(of: services, order: categoryOrder) }

    /// Adds a category at the end of her order (D182). Returns its name; nil for an empty name, one she has, or a
    /// write that failed (which says so).
    @discardableResult
    func addCategory(_ raw: String) async -> String? {
        guard let added = CategoryOrderRules.adding(raw, to: categories), let name = added.last else { return nil }
        return await writeCategoryOrder(added) ? name : nil
    }

    /// Entry point for the drag handles of the Categories screen; `moveCategoryAsync` is what tests await.
    func moveCategory(from source: IndexSet, to destination: Int) {
        Task { await moveCategoryAsync(from: source, to: destination) }
    }

    func moveCategoryAsync(from source: IndexSet, to destination: Int) async {
        let after = CategoryOrderRules.moving(categories, from: source, to: destination)
        guard after != categories else { return }
        _ = await writeCategoryOrder(after)
    }

    /// How many of her services are in `category`: a row of the Categories screen and "N services will have no
    /// category".
    func serviceCount(in category: String) -> Int {
        ServiceCategoryRules.count(of: category, among: services)
    }

    /// Renames `category` on every service in it, in one write (PICK-2). A name of another category (of `names`,
    /// her categories by default) joins the two under that one's spelling. Returns the name the category has now; nil
    /// when nothing changed (an empty or identical name, or a write that failed, which says so). A category only the
    /// service form knows yet has no service to rewrite, so it is renamed without a write.
    @discardableResult
    func renameCategory(_ category: String, to raw: String, among names: [String]? = nil) async -> String? {
        guard let name = ServiceCategoryRules.newName(renaming: category, to: raw, among: names ?? categories)
        else { return nil }
        let changed = ServiceCategoryRules.renaming(category, to: name, among: services)
        let order = CategoryOrderRules.renaming(category, to: name, in: categories)
        let written = await writeCategoryChange(changed) { [weak self] in
            _ = await self?.renameCategory(category, to: raw, among: names)
        }
        guard written else { return nil }
        if categoryOrder != nil { _ = await writeCategoryOrder(order) }
        return name
    }

    /// Deletes `category`: its services stay, with no category, written together. Returns whether it was done. She
    /// confirmed it first, so the toast has no Undo.
    @discardableResult
    func deleteCategory(_ category: String) async -> Bool {
        let changed = ServiceCategoryRules.clearing(category, among: services)
        let order = CategoryOrderRules.removing(category, from: categories)
        let written = await writeCategoryChange(changed) { [weak self] in _ = await self?.deleteCategory(category) }
        guard written else { return false }
        if categoryOrder != nil { _ = await writeCategoryOrder(order) }
        toasts?.show(ServicesToast.categoryDeleted.message)
        return true
    }
}
