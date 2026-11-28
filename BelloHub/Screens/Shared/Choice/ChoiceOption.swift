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
    /// A client's id: the row starts with her avatar (the clients' lists only).
    var avatarID: String?
}
