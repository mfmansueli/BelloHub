//
//  FormRememberedSource.swift
//  BelloHub
//

import Foundation

/// Where what a client's field says came from: the newest answer she kept it from, while the field still says it.
enum FormRememberedSource {
    /// The day each field was written from an answer, by field key. A field changed since has none.
    static func dates(of entries: [RecordFieldEntry], responses: [FormResponse]) -> [String: Date] {
        var dates: [String: Date] = [:]
        for entry in entries {
            let newest = responses.flatMap { $0.fieldUpdates ?? [] }
                .filter { $0.after.key == entry.key }
                .max { $0.at < $1.at }
            if let newest, newest.after.value == entry.value { dates[entry.key] = newest.at }
        }
        return dates
    }
}
