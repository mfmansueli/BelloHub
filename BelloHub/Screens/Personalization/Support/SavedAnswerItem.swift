//
//  SavedAnswerItem.swift
//  BelloHub
//

/// One answer of a "Respostas salvas" list, as the edit sheet and the deletion question carry it.
struct SavedAnswerItem: Identifiable, Hashable, Sendable {
    let name: String
    var id: String { name }
}
