//
//  ClientsViewModel+Doubled.swift
//  BelloHub
//

import Foundation

/// D208: one quiet line over the list when a client is on it twice (the same phone, filed on two devices before D208
/// or imported twice). Merge opens "Merge with a duplicate" (`ClientMergeSheet`) on the client she has had longest,
/// with the copy listed first; Keep both stops asking about those copies.
extension ClientsViewModel {
    /// The first doubled client she has not kept apart; nil while the list is loading or failed.
    var doubled: DuplicateGroup<Client>? {
        guard !isLoading, errorMessage == nil else { return nil }
        return ClientDuplicateRules.doubled(in: clients).first { !keptDuplicateKeys.contains($0.key) }
    }

    func keepDoubledApart() {
        guard let doubled else { return }
        keptDuplicates.keep([doubled.key])
        keptDuplicateKeys.insert(doubled.key)
    }
}
