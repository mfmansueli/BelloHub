//
//  ApprovalAuthenticating.swift
//  BelloHub
//

/// The check right before her device seals its key for a new one (K8, security checklist 3): never the app lock's
/// grace period. A protocol so tests and UI tests approve without a face.
protocol ApprovalAuthenticating: Sendable {
    /// Face ID (or Touch ID, Optic ID) when it is set up, the passcode only when it is not. `.unavailable` only when
    /// the iPhone has no passcode at all (SEC-28): then approving is not offered.
    func authenticateForApproval(reason: String) async -> BiometricResult
}
