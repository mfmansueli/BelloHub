//
//  DuplicateMergeRepository.swift
//  BelloHub
//

import Foundation

/// Merging two copies of one service or tag into one (D211, "Same service twice"), each in one write so a failure
/// leaves both copies as they were. Composed into `ClientRecordRepository`.
protocol DuplicateMergeRepository: Sendable {
    /// Points everything at service `extra` to `kept` instead (`ServiceMerge`) and deletes `extra`.
    func mergeService(_ extra: UUID, into kept: UUID) async throws
    /// Gives every client who carries tag `extra` the tag `kept` instead (`TagMerge`) and deletes `extra`.
    /// Returns how many clients changed.
    @discardableResult
    func mergeTag(_ extra: UUID, into kept: UUID) async throws -> Int
}
