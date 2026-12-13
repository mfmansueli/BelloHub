//
//  CSVRecord.swift
//  BelloHub
//

import Foundation

/// One record of a file. `number` counts every record of the file, blank ones included, so it matches the row number
/// Excel and Numbers show and "row 12" in a message points at the row she sees.
struct CSVRecord: Equatable, Sendable {
    let number: Int
    let fields: [String]
}
