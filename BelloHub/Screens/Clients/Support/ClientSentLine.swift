//
//  ClientSentLine.swift
//  BelloHub
//

import Foundation

/// One History line for what the client sent through a form link on one day (D188 H6): "Sent photos and files", with
/// how many of each. Opened, it goes to her photos or Documents.
struct ClientSentLine: Identifiable, Equatable, Sendable {
    /// The day, so one day is one line.
    let id: String
    let at: Date
    let photos: Int
    let files: Int
}
