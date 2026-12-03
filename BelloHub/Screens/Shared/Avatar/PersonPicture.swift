//
//  PersonPicture.swift
//  BelloHub
//

import SwiftUI

/// The round picture of a row in a list of people (`PersonRow`), drawn the same at every text size.
struct PersonPicture: View {
    /// Who the picture is of.
    enum Person {
        /// Someone in the vault: her photo, or the initials.
        case client(UUID)
        /// Someone who is not in the vault (the waitlist, a file): always the initials.
        case unknown(id: String)
    }

    let name: String
    let person: Person

    var body: some View {
        Group {
            switch person {
            case .client(let id): PhotoAvatar(name: name, ownerID: id, size: PersonRowMetrics.picture)
            case .unknown(let id): Avatar(name: name, id: id, size: PersonRowMetrics.picture)
            }
        }
        .fixedAvatarText()
    }
}
