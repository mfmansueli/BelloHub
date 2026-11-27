//
//  PersonalizationViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Actions of Personalization: add, rename, reorder, archive and restore her saved options, through
/// `OptionCatalogService`, with one plain message when a change could not be saved. An archive leaves the list she is
/// looking at, so it says "Archived" with Undo (toasts.md S42); Restore in the Archived section stays the lasting way.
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

    // MARK: - Changes

    func add(_ name: String, to context: OptionContext) {
        Task { await perform { [options] in _ = try await options.add(name, to: context) } }
    }

    func rename(_ id: UUID, to name: String) {
        Task { await perform { [options] in try await options.rename(id, to: name) } }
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
}
