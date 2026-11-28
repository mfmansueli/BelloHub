//
//  PersonalizationViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Actions of Personalization: add, rename, reorder, archive, restore and delete her saved options, through
/// `OptionCatalogService`, with one plain message when a change could not be saved. An archive leaves the list she is
/// looking at, so it says "Archived" with Undo (toasts.md S42); Restore in the Archived section stays the lasting way.
/// A delete is confirmed first (`SavedOptionEditing`), so its toast has no Undo. The client knowledge lists and the
/// visit form rename and delete a saved word through this same model (owner, 2026-11-28: one rule per item).
@MainActor
@Observable
final class PersonalizationViewModel {
    /// A change that could not be saved (a duplicate name, an empty one, the vault), shown in an alert.
    var errorMessage: String?

    private let options: OptionCatalogService
    private let toasts: ToastService?

    init(options: OptionCatalogService, toasts: ToastService? = nil) {
        self.options = options
        self.toasts = toasts
    }

    // MARK: - Reading

    func load() async {
        await options.loadIfNeeded()
    }

    func active(in context: OptionContext) -> [SavedOption] {
        options.options(in: context)
    }

    func archived(in context: OptionContext) -> [SavedOption] {
        options.options(in: context, includingArchived: true).filter(\.isArchived)
    }

    func names(in context: OptionContext) -> [String] {
        options.names(in: context)
    }

    /// The option with this id as the catalog holds it now (after a rename, its new name).
    func option(id: UUID) -> SavedOption? {
        options.options.first { $0.id == id }
    }

    // MARK: - Changes

    func add(_ name: String, to context: OptionContext) {
        Task { await perform { [options] in _ = try await options.add(name, to: context) } }
    }

    func rename(_ id: UUID, to name: String) {
        Task { await renameAsync(id, to: name) }
    }

    /// Returns whether the new name was saved; a duplicate or a failed write is said in the alert.
    @discardableResult
    func renameAsync(_ id: UUID, to name: String) async -> Bool {
        await perform { [options] in try await options.rename(id, to: name) }
    }

    func move(in context: OptionContext, from source: IndexSet, to destination: Int) {
        Task { await perform { [options] in try await options.move(in: context, from: source, to: destination) } }
    }

    func archive(_ id: UUID) {
        Task { await archiveAsync(id) }
    }

    func archiveAsync(_ id: UUID) async {
        guard await perform({ [options] in try await options.setArchived(id, true) }) else { return }
        // The catalog lives at the root, so Undo still works after she leaves the screen (this view model is gone).
        toasts?.show(Self.archivedText, action: ToastAction(.undo) { [weak self, options] in
            Task {
                if let self {
                    await self.restoreAsync(id)
                } else {
                    try? await options.setArchived(id, false)
                }
            }
        })
    }

    func restore(_ id: UUID) {
        Task { await restoreAsync(id) }
    }

    func restoreAsync(_ id: UUID) async {
        await perform { [options] in try await options.setArchived(id, false) }
    }

    func delete(_ id: UUID) {
        Task { await deleteAsync(id) }
    }

    /// Deletes the option from her list; what she wrote with it stays. Confirmed first, so "Deleted" has no Undo.
    /// Returns whether it was deleted.
    @discardableResult
    func deleteAsync(_ id: UUID) async -> Bool {
        guard await perform({ [options] in try await options.delete(id) }) else { return false }
        toasts?.show(Self.deletedText)
        return true
    }

    // MARK: - Private

    /// Runs a change and says plainly when it could not be saved. Returns whether it was saved.
    @discardableResult
    private func perform(_ change: () async throws -> Void) async -> Bool {
        do {
            try await change()
            return true
        } catch OptionCatalogService.Problem.duplicate(let existing) {
            errorMessage = String(interface: LocalizedStringResource(
                "personalization.error.duplicate", defaultValue: "“\(existing)” is already in this list."
            ))
        } catch {
            errorMessage = String(interface: LocalizedStringResource("personalization.error.save"))
        }
        return false
    }

    // MARK: - Texts

    static var archivedText: String {
        String(interface: LocalizedStringResource("toast.personalization.archived", defaultValue: "Archived"))
    }

    static var deletedText: String {
        String(interface: LocalizedStringResource("toast.personalization.deleted", defaultValue: "Deleted"))
    }
}
