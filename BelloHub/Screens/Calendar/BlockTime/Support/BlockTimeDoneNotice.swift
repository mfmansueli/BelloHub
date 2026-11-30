//
//  BlockTimeDoneNotice.swift
//  BelloHub
//

/// One notice the Block time done screen can show (D125): visits that could not be canceled, the share sheet in
/// place of a chat that did not open, and visits she kept inside the blocked time.
enum BlockTimeDoneNotice: Hashable, Identifiable, Sendable {
    case failed
    case shareFallback
    case kept

    var id: Self { self }
}
