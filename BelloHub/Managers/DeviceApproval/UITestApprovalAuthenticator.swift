//
//  UITestApprovalAuthenticator.swift
//  BelloHub
//

#if DEBUG
/// Face ID for the approve step of a UI-test launch: it always answers yes, because a test cannot show its face.
/// DEBUG only.
struct UITestApprovalAuthenticator: ApprovalAuthenticating {
    func authenticateForApproval(reason: String) async -> BiometricResult { .success }
}
#endif
