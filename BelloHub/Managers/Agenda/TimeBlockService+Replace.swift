//
//  TimeBlockService+Replace.swift
//  BelloHub
//

import Foundation

extension TimeBlockService {
    /// A changed block could not take the old one's place.
    enum ReplaceFailure: Error, Equatable {
        /// The new block is written and the old one could not be removed, nor the new one taken back: both are there.
        case bothKept
    }

    /// Writes `blocks` and then removes the block they replace (WORK-13): written first, so a failure never loses
    /// her time off. If the old one cannot be removed, the new ones are taken back so nothing changed; only if that
    /// fails too does it throw `ReplaceFailure.bothKept` (toasts.md W03). Any other error means nothing was written.
    func block(_ blocks: [TimeBlock], replacing oldID: UUID?) async throws {
        try await block(blocks)
        guard let oldID else { return }
        do {
            try await removeBlock(id: oldID)
        } catch {
            do {
                for block in blocks { try await removeBlock(id: block.id) }
            } catch {
                throw ReplaceFailure.bothKept
            }
            throw error
        }
    }
}
