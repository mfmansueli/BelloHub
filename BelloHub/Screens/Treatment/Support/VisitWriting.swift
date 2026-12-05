//
//  VisitWriting.swift
//  BelloHub
//

import Foundation

/// The written fields the writing page goes through, in the line's order (D163, R8). Pure.
struct VisitWriting: Identifiable, Equatable, Sendable {
    /// One place to write: its key in the draft and its name.
    struct Place: Identifiable, Equatable, Sendable {
        let key: String
        let name: String
        /// Her own note, which no client and no message ever gets.
        var isPrivate = false

        var id: String { key }
    }

    let places: [Place]
    var key: String

    var id: String { "writing" }
    var current: Place? { places.first { $0.key == key } }
    var previous: Place? { neighbor(-1) }
    var next: Place? { neighbor(1) }

    private func neighbor(_ step: Int) -> Place? {
        guard let index = places.firstIndex(where: { $0.key == key }), places.indices.contains(index + step)
        else { return nil }
        return places[index + step]
    }

    /// Every written field of the line, the reaction after "How it went", and the words of the return when she is
    /// writing them.
    static func make(_ line: VisitLine, startingAt key: String, returnName: String) -> VisitWriting {
        var places: [Place] = []
        for entry in line.entries {
            switch entry.kind {
            case .field(let field) where field.input == .text:
                places.append(Place(
                    key: field.key, name: field.name,
                    isPrivate: field.role == .notes || field.role == .nextVisitReminder
                ))
            case .result(let reaction?): places.append(Place(key: reaction.key, name: reaction.name))
            case .nextVisit where key == TreatmentFormField.nextSessionKey:
                places.append(Place(key: key, name: returnName))
            case .field, .result, .nextVisit: continue
            }
        }
        return VisitWriting(places: places, key: key)
    }
}
