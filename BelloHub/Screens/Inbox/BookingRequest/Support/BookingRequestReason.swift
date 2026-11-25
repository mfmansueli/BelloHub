//
//  BookingRequestReason.swift
//  BelloHub
//

/// Which "why it waits" notice 2.10 shows (D13, D15, D42, D61). Pure, and the one owner of that choice: what the
/// server said (`pendingReason`) and what this iPhone knows now (whether approving needs the plan) can differ, and the
/// screen must say what Approve will do.
enum BookingRequestReason: Equatable, Sendable {
    /// The client reached her no-show limit (D13).
    case noShowLimit
    /// A new client while the free registrations are used and there is no plan: Approve opens the paywall (D61).
    case planNeeded
    /// The server held it for the free registrations, but she can approve it now: she has a plan since, or the client
    /// is already one of hers.
    case heldForPlan
    /// Her own rule asks new clients to wait for her yes (D15), or the server gave no reason.
    case newClient

    /// `needsPlan` wins: it changes what Approve does, so the notice must explain it whatever the server's reason.
    static func make(pendingReason: PendingReason?, needsPlan: Bool) -> BookingRequestReason {
        if needsPlan { return .planNeeded }
        switch pendingReason {
        case .noShowLimit?: return .noShowLimit
        case .freeRegistrationsUsed?: return .heldForPlan
        case .newClient?, nil: return .newClient
        }
    }
}
