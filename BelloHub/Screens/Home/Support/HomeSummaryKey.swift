//
//  HomeSummaryKey.swift
//  BelloHub
//

import Foundation

/// When the next visit's summary is read again: another visit, its client edited, or a record written.
struct HomeSummaryKey: Equatable {
    let visit: AgendaDigest.Visit
    let marks: [RecordMark]
}
