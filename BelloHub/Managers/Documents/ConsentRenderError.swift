//
//  ConsentRenderError.swift
//  BelloHub
//

import Foundation

/// Why a document she attached cannot become a consent (D227).
enum ConsentRenderError: Error, Equatable, Sendable {
    /// Not a PDF or a picture the iPhone can draw.
    case unreadable
    /// More pages than `ConsentPageRules.maxPages`.
    case tooManyPages
}
