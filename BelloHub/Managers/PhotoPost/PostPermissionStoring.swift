//
//  PostPermissionStoring.swift
//  BelloHub
//

/// Remembers that she ticked the permission box of a post (D143l): asked once, and it never blocks sharing.
protocol PostPermissionStoring: Sendable {
    func isConfirmed() -> Bool
    func setConfirmed(_ confirmed: Bool)
}
