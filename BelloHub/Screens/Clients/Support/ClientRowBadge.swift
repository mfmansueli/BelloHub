//
//  ClientRowBadge.swift
//  BelloHub
//

import Foundation

/// The one chip of a client row: what needs her first ("cancels often"), then her first tag, so the row never carries
/// more than one. "First visit" is not a chip: it is the row's second line (D160). Always a word, never color alone.
enum ClientRowBadge: Equatable, Sendable {
    case cancelsOften
    case tag(String)
    case none

    static func make(for entry: ClientListEntry, tagsByID: [UUID: Tag]) -> ClientRowBadge {
        if entry.habits.cancelsOften { return .cancelsOften }
        let names = entry.client.tagIDs.compactMap { tagsByID[$0]?.name }
        return names.first.map { .tag($0) } ?? .none
    }
}
