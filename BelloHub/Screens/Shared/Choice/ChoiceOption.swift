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
}
