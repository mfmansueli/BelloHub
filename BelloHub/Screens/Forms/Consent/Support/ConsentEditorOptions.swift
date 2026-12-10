//
//  ConsentEditorOptions.swift
//  BelloHub
//

import Foundation

/// What a consent asks besides its words (D227, D228): her image-use words, her document, initials on each of its
/// pages, and whether this version asks the clients who signed an earlier one to sign again.
struct ConsentEditorOptions: Hashable, Sendable {
    var imageUse: String?
    var attachment: ConsentAttachment?
    var asksInitials = false
    var asksSignedAgain = false
}
