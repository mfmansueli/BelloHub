//
//  ClientsWinBackStrip.swift
//  BelloHub
//

import Foundation

/// When Clients shows the "Not back in 2+ months" strip (CV-CL1, FD-39): on the whole list and on the filter of those
/// due to return, never during a search or under another filter (tags, To review, Archived), which look for someone
/// else. Earlier only the filter showed it (5J); the approved board keeps it over the whole list.
enum ClientsWinBackStrip {
    /// How many the strip counts: zero hides it.
    static func count(filter: ClientListFilter, isSearching: Bool, candidates: Int) -> Int {
        guard !isSearching else { return 0 }
        switch filter {
        case .all, .dueToReturn: return candidates
        default: return 0
        }
    }
}
