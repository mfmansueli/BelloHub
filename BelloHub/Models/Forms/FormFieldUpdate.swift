//
//  FormFieldUpdate.swift
//  BelloHub
//

import Foundation

/// One client record field she updated from an answer (FORMS-C, D133): what it said before (nil when it was empty),
/// what it says now and when. Kept on the answer, so the record can say where the change came from and nothing she
/// had written is lost.
struct FormFieldUpdate: Hashable, Codable, Sendable {
    var before: RecordFieldEntry?
    var after: RecordFieldEntry
    var at: Date
    /// The same for every attempt of one update she confirmed, so a retry after a lost answer never writes it twice.
    /// Nil for an update made before this was kept.
    var operationID: UUID?

    init(before: RecordFieldEntry?, after: RecordFieldEntry, at: Date, operationID: UUID? = nil) {
        self.before = before
        self.after = after
        self.at = at
        self.operationID = operationID
    }

    var key: String { after.key }
}
