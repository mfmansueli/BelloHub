//
//  ChoiceOption.swift
//  BelloHub
//

import Foundation

/// One row of a pushed choice list (`ChoiceListView`): what it shows and, for a client, whose avatar.
struct ChoiceOption<ID: Hashable>: Identifiable {
    let id: ID
    let title: String
    var subtitle: String?
    /// A client's id: the row starts with her avatar, with her photo when there is one (the clients' lists only).
    var avatarOwnerID: UUID?
    /// One of her own items (a tag, a service, a product…): the row offers Edit and Delete, by swipe and long press.
    /// Fixed system options (languages, countries, durations) leave it off.
    var isEditable = false
    /// A name for the row's identifier that does not move with the list's order (a region's or a currency's code):
    /// `<idPrefix>.<identifier>`. Nil numbers the row by its position.
    var identifier: String?
    /// Drawn before the title and not read by VoiceOver: a country's flag, whose name is the title.
    var emoji: String?
}
