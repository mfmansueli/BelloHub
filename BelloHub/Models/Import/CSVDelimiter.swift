//
//  CSVDelimiter.swift
//  BelloHub
//

import Foundation

/// The field separators spreadsheets use: Excel in English locales writes commas, in most others semicolons (the
/// comma is their decimal mark), and Numbers and Google Sheets can write tabs.
enum CSVDelimiter: UInt8, CaseIterable, Sendable {
    case comma = 0x2C
    case semicolon = 0x3B
    case tab = 0x09
}
