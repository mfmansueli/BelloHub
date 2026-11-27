//
//  NewAppointmentViewModel+Clients.swift
//  BelloHub
//

import Foundation

extension NewAppointmentViewModel {
    static let visibleClientLimit = 6

    /// The clients the list shows: the chosen one first, then those that match the search, a handful at a time.
    var visibleClients: [Client] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = clients.filter {
            !$0.isArchived && (query.isEmpty || ClientSearch.matches($0, query: query, tags: []))
        }
        let chosen = matches.filter { $0.id == clientID }
        let others = matches.filter { $0.id != clientID }
        return Array((chosen + others).prefix(Self.visibleClientLimit))
    }
}
