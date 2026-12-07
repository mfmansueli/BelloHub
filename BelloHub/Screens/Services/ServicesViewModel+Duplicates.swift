//
//  ServicesViewModel+Duplicates.swift
//  BelloHub
//

import Foundation

/// "Same service twice" (D211): a service on her list more than once (setups run on two iPhones before D207) is
/// offered once as one line above the list; with her yes, each copy is merged into the one that stays.
extension ServicesViewModel {
    /// The groups to offer: not while the list is loading or failed, and not the ones she chose to keep apart.
    var duplicateGroups: [DuplicateGroup<Service>] {
        guard merger != nil, hasLoaded, errorMessage == nil else { return [] }
        return ServiceDuplicateRules.groups(in: services).filter { !keptDuplicateKeys.contains($0.key) }
    }

    /// "Brow design, Lash lift": the names the line and the dialog say.
    var duplicateNames: String {
        duplicateGroups.map(\.kept.name).formatted(.list(type: .and))
    }

    /// Entry point for the dialog's Merge; `mergeDuplicatesAsync` is what tests await.
    func mergeDuplicates() {
        Task { await mergeDuplicatesAsync() }
    }

    /// Merges every copy into the one that stays, then reads the list again. A failure stops where it was: what was
    /// merged stays merged, the rest is still there, and Try again goes on.
    func mergeDuplicatesAsync() async {
        guard let merger else { return }
        let groups = duplicateGroups
        guard !groups.isEmpty else { return }
        do {
            for group in groups {
                for extra in group.extras { try await merger.mergeService(extra.id, into: group.kept.id) }
            }
            await loadAsync()
            toasts?.show(ServicesToast.merged.message)
        } catch {
            await loadAsync()
            report { [weak self] in await self?.mergeDuplicatesAsync() }
        }
    }

    /// "Keep both": the copies on screen now are not offered again.
    func keepDuplicates() {
        rememberKept(duplicateGroups.map(\.key))
    }
}
