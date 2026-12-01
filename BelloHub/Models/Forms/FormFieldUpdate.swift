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

    var key: String { after.key }
}
