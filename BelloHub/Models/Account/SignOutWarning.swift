//
//  SignOutWarning.swift
//  BelloHub
//

import Foundation

/// The words of every sign-out dialog (Account, Locked): what signing out keeps, then, when some of her changes have
/// not reached the server yet, that signing out now deletes them (toasts.md E16; before, the queue was dropped in
/// silence). Pure, and in Models because two features use it.
enum SignOutWarning {
    static func message(_ base: String, unsentChanges: Int) -> String {
        guard unsentChanges > 0 else { return base }
        return base + "\n\n" + unsentLine(unsentChanges)
    }

    static func unsentLine(_ count: Int) -> String {
        String(interface: LocalizedStringResource(
            "signOut.unsentChanges",
            defaultValue: "\(count) changes haven't been sent yet. Signing out now deletes them."
        ))
    }
}
