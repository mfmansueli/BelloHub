//
//  UITestRecoveryKeySaver.swift
//  BelloHub
//

#if DEBUG
/// The Passwords save of a UI-test launch: no system sheet; `-uiRecoveryKey decline` makes it fail. DEBUG only.
struct UITestRecoveryKeySaver: RecoveryKeySaving {
    let declines: Bool

    func save(password: String, account: String) async throws {
        if declines { throw SharedWebCredentialSaver.Failure.declined }
    }

    func remove(account: String) async throws {}
}
#endif
