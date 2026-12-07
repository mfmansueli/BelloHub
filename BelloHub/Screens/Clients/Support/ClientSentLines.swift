//
//  ClientSentLines.swift
//  BelloHub
//

import Foundation

/// Groups what the client sent through her form links into one History line per day (D188 H6), newest first. Only what
/// she sent counts; a photo or file the professional added is part of a visit or of Documents. Pure.
enum ClientSentLines {
    static func make(photos: [Photo], files: [ClientFile], calendar: Calendar) -> [ClientSentLine] {
        let sent = photos.filter(\.fromClient).map { ($0.takenAt, true) }
            + files.filter(\.fromClient).map { ($0.createdAt, false) }
        let byDay = Dictionary(grouping: sent) { calendar.startOfDay(for: $0.0) }
        return byDay.map { day, items in
            ClientSentLine(
                id: String(Int(day.timeIntervalSinceReferenceDate)), at: items.map(\.0).max() ?? day,
                photos: items.filter(\.1).count, files: items.filter { !$0.1 }.count
            )
        }
        .sorted { ($0.at, $0.id) > ($1.at, $1.id) }
    }
}
