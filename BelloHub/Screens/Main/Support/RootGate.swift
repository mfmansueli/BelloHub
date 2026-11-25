//
//  RootGate.swift
//  BelloHub
//

/// The one rule that decides which screen is shown: signed out goes to welcome or sign-in, signed in without a setup
/// goes to the onboarding, a set-up workspace is locked or open. The lock wins over the onboarding too: locking clears
/// the vault keys, so a setup shown while locked could not save anything sealed. Pure, so every combination is tested.
enum RootGate {
    static func stage(
        sessionState: SessionService.State,
        hasCompletedSetup: Bool,
        isLocked: Bool,
        signInMode: SignInMode?
    ) -> RootStage {
        switch sessionState {
        case .unknown:
            return .loading
        case .signedOut:
            return signInMode.map(RootStage.signIn) ?? .welcome
        case .signedIn:
            if isLocked { return .locked }
            return hasCompletedSetup ? .app : .setup
        }
    }
}
