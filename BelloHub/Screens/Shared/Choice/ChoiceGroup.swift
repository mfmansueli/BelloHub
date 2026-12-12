//
//  ChoiceGroup.swift
//  BelloHub
//

import Foundation

/// A headed part of a `ChoiceListView` ("Recent" over her latest clients, "Everyone" over the rest, CV-NA2): its
/// title and the ids of the options under it, in the list's own order.
struct ChoiceGroup<ID: Hashable> {
    let title: LocalizedStringResource
    let ids: [ID]
}
