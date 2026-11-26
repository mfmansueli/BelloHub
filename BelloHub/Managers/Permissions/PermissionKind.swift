//
//  PermissionKind.swift
//  BelloHub
//

/// The system permissions the app asks for, in the order the onboarding explains them. No microphone until voice
/// ships (D53, D83): the app has no microphone code and no microphone purpose string, so App Review sees no request
/// for something the build does not do.
enum PermissionKind: String, CaseIterable, Identifiable, Sendable {
    case notifications
    case camera
    case contacts

    var id: String { rawValue }
}
