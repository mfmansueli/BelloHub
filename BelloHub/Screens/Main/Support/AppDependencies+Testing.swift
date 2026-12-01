//
//  AppDependencies+Testing.swift
//  BelloHub
//

extension AppDependencies {
    /// A development launch may grant session-only access without replacing the real account, vault or network.
    /// Release compiles out the grant; a launch argument never becomes a shipped entitlement.
    func applyingTestingOptions(_ options: LaunchOptions) -> AppDependencies {
        #if DEBUG
        subscription.setProTestingEnabled(options.enablesProTesting)
        #endif
        return self
    }
}
