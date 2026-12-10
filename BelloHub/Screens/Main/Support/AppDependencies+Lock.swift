//
//  AppDependencies+Lock.swift
//  BelloHub
//

import Foundation

extension AppDependencies {
    /// The app lock with the check that the key on this iPhone opens her records (D201), live and in UI tests alike.
    static func makeAppLock(
        keyManager: KeyManager, vault: VaultService, defaults: UserDefaults,
        biometrics: any BiometricAuthenticating = LocalAuthenticationBiometrics()
    ) -> AppLockService {
        AppLockService(
            keyManager: keyManager,
            keyCheck: VaultKeyCheckService(vault: vault, keys: keyManager, defaults: defaults),
            biometrics: biometrics, defaults: defaults
        )
    }
}
