//
//  SignOutWarning.swift
//  BelloHub
//

import Foundation

/// The words of every sign-out dialog (Account, Locked): the question, then, when some of her changes have not reached
/// the server yet, that signing out now deletes them (toasts.md E16; before, the queue was dropped in silence). That
/// line goes in the title, not the message: iOS draws a confirmation's message in its own grey, under 4.5:1 on light
/// glass, and she must read it before choosing (D365, FD-77). Pure, and in Models because two features use it.
enum SignOutWarning {
    static func title(_ question: String, unsentChanges: Int) -> String {
        guard unsentChanges > 0 else { return question }
        return question + "\n" + unsentLine(unsentChanges)
    }

    static func unsentLine(_ count: Int) -> String {
        String(interface: LocalizedStringResource(
            "signOut.unsentChanges",
            defaultValue: "\(count) changes haven't been sent yet. Signing out now deletes them."
        ))
    }
}
