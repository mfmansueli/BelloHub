//
//  ClientHealthStart.swift
//  BelloHub
//

import Foundation

/// The sheet Health and consents opens by itself when another screen sent her there to record something (WORK-15):
/// the "No consent" and "No patch test" lines before a visit lead straight to the form, not to the folder.
enum ClientHealthStart: String, Hashable, Identifiable, Sendable {
    case consent
    case patchTest

    var id: String { rawValue }
}
