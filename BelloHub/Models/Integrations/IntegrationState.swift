//
//  IntegrationState.swift
//  BelloHub
//

/// How an integration row reads: connected, something she can connect, or refused in Settings. An integration that is
/// not built has no row at all (D83), so there is no "coming soon" state.
enum IntegrationState: Equatable, Sendable {
    case connected
    case available
    /// Access was refused on this iPhone; the row sends her to Settings.
    case deniedInSettings
}
