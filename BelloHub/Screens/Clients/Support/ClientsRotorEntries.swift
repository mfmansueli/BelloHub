//
//  ClientsRotorEntries.swift
//  BelloHub
//

import Foundation

/// The Clients list's VoiceOver rotors (accessibility-excellence.md section 3, item 1): from client to client among the
/// ones she noted an allergy for, or whose history says they cancel often, in the list's order, skipping everyone
/// else. Only what she wrote or what the row already shows; never a judgement of its own (organizer, not clinical).
enum ClientsRotorEntries {
    /// One stop: `id` is the row's identity in the list's `ForEach` (the client's id).
    struct Stop: Identifiable, Hashable, Sendable {
        let id: UUID
        let label: String
    }

    /// "Ana Costa, Latex, Fragrance": the clients in `entries` (already filtered and searched) with an allergy noted.
    static func allergies(_ entries: [ClientListEntry], locale: Locale) -> [Stop] {
        entries.compactMap { entry in
            let allergies = entry.client.allergies.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            guard !allergies.isEmpty else { return nil }
            return Stop(id: entry.id, label: SpokenLabel.join([entry.client.name] + allergies, locale: locale))
        }
    }

    /// The clients the row marks "Cancels often" (`HabitsCalculator`), by name.
    static func cancelsOften(_ entries: [ClientListEntry], locale: Locale) -> [Stop] {
        entries.filter(\.habits.cancelsOften).map {
            Stop(id: $0.id, label: SpokenLabel.join([$0.client.name], locale: locale))
        }
    }
}
