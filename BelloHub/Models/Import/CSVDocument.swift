//
//  CSVDocument.swift
//  BelloHub
//

import Foundation

struct CSVDocument: Equatable, Sendable {
    let delimiter: CSVDelimiter
    let records: [CSVRecord]
}
