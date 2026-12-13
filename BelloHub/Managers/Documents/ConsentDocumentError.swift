//
//  ConsentDocumentError.swift
//  BelloHub
//

import Foundation
import UniformTypeIdentifiers

/// Why a chosen file cannot become a consent document.
enum ConsentDocumentError: Error, Equatable, Sendable {
    case unreadable
    case tooLarge
    case unsupportedType
}
