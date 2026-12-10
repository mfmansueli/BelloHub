//
//  RootStage.swift
//  BelloHub
//

/// Which screen the app is on: the state gate of `RootView` (CLAUDE.md section 2).
enum RootStage: Equatable, Sendable {
    /// The first instant of a launch, before the saved session was read.
    case loading
    case welcome
    case signIn(SignInMode)
    /// Signed in, workspace not set up yet: the onboarding.
    case setup
    case locked
    case app
    /// Signed in with an Apple ID that is not the owner of the workspace this iPhone holds (D-B).
    case otherWorkspace
    /// Her account was deleted on another of her devices (L3): one screen, then the start.
    case deletedElsewhere

    /// No session on this phone: the welcome or the sign-in.
    var isSignedOut: Bool {
        switch self {
        case .welcome, .signIn: true
        case .loading, .setup, .locked, .app, .otherWorkspace, .deletedElsewhere: false
        }
    }
}
