//
//  ConsentStatus.swift
//  BelloHub
//

import Foundation

/// Where the client stands on her consent, as Before you start reads it (D188, plan section 10 item 7): signed, waiting
/// for a signature, or none. The consent records are the one owner: a paper she noted as not signed yet, or a consent
/// link sent and not signed, waits; there is no second rule. Health forms are not consents and never count here.
enum ConsentStatus: Equatable, Sendable {
    case signed(Date)
    /// Since when the oldest one has waited.
    case waiting(since: Date)
    case none

    /// The latest signature wins; otherwise what waits; otherwise none. `waitingLinks` are the days consent links
    /// were sent and not answered (consents by link, F6).
    static func make(consents: [ConsentRecord], waitingLinks: [Date] = []) -> ConsentStatus {
        let papers = consents.filter { $0.kind != .healthForm }
        if let signed = papers.filter(\.isSigned).map(\.effectiveDate).max() { return .signed(signed) }
        let waiting = papers.filter { !$0.isSigned }.map(\.createdAt) + waitingLinks
        if let since = waiting.min() { return .waiting(since: since) }
        return .none
    }

    var signedAt: Date? {
        if case .signed(let date) = self { date } else { nil }
    }
}
