//
//  ClientHealthStart.swift
//  BelloHub
//

import Foundation

/// The sheet a pre-visit line asks for (WORK-15): the "No consent" and "No patch test" lines before a visit open the
/// form itself over the appointment (`HealthStartSheets`, D173).
enum ClientHealthStart: String, Hashable, Identifiable, Sendable {
    case consent
    case patchTest

    var id: String { rawValue }
}
