//
//  ImportFileError.swift
//  BelloHub
//

import Foundation
import UniformTypeIdentifiers

/// Why a spreadsheet could not be read.
enum ImportFileError: Error, Equatable, Sendable {
    case unreadable
    case tooLarge
}
