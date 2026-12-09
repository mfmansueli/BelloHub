//
//  FormTextReadError.swift
//  BelloHub
//

/// Why her form could not be read. Each has its own words on the screen, and a Word file that cannot be read offers
/// to scan the page instead (plan section 5, "Word files").
enum FormTextReadError: Error, Equatable, Sendable {
    /// The file could not be opened.
    case unreadable
    /// The file is in iCloud, not on this iPhone, and could not be downloaded (offline, or too slow).
    case needsInternet
    /// iCloud lists the file, but this iPhone does not have it yet (still syncing, or her iCloud is full): duplicating
    /// it in Files makes a copy that opens.
    case notOnThisIPhone
    /// The file is not a picture, a PDF or a Word document.
    case unsupportedType
    /// The file is larger than `FormTextReader.maximumBytes`.
    case tooLarge
    /// It opened, but no text was found on it (a blank page, a photo of something else).
    case noText
    /// A Word file WebKit could not show.
    case wordUnreadable
    /// She stopped a long read (form import fidelity, C10). Nothing is said: the screen goes back to where it was.
    case cancelled
}
