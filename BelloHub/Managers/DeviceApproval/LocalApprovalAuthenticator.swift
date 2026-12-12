//
//  LocalApprovalAuthenticator.swift
//  BelloHub
//

import LocalAuthentication

/// `ApprovalAuthenticating` with a fresh `LAContext` every time and no reuse of an earlier unlock. Biometrics only
/// when they are enrolled: a thief who watched her passcode must not approve his own device from her unlocked iPhone.
struct LocalApprovalAuthenticator: ApprovalAuthenticating {
    func authenticateForApproval(reason: String) async -> BiometricResult {
        let context = LAContext()
        context.touchIDAuthenticationAllowableReuseDuration = 0
        var error: NSError?
        let policy: LAPolicy = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
            ? .deviceOwnerAuthenticationWithBiometrics : .deviceOwnerAuthentication
        error = nil
        guard context.canEvaluatePolicy(policy, error: &error) else {
            return (error as? LAError)?.code == .passcodeNotSet ? .unavailable : .failed
        }
        do {
            return try await context.evaluatePolicy(policy, localizedReason: reason) ? .success : .failed
        } catch let failure as LAError {
            switch failure.code {
            case .userCancel, .systemCancel, .appCancel, .userFallback: return .cancelled
            case .passcodeNotSet: return .unavailable
            default: return .failed
            }
        } catch {
            return .failed
        }
    }
}
