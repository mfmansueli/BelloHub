//
//  CheckinRepository.swift
//  BelloHub
//

import Foundation

/// The check-ins clients sent, kept in their record (FT-10). Composed into `ClientRecordRepository` like the other
/// focused protocols; they go with the client's data and move with a merge.
protocol CheckinRepository: Sendable {
    /// A client's check-ins, newest first.
    func checkins(for clientID: UUID) async throws -> [ClientCheckin]
    /// Saves a check-in. One with the `sourceID` of a check-in already kept is a no-op: the same message kept twice
    /// (a retry after a failed acknowledgement) stays one entry.
    func save(_ checkin: ClientCheckin) async throws
}
