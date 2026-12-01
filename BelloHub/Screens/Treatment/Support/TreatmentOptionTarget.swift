//
//  TreatmentOptionTarget.swift
//  BelloHub
//

import Foundation

/// One of her options picked for Edit or Delete on a visit-form list: the name the list shows and where it is kept.
struct TreatmentOptionTarget: Identifiable, Equatable, Sendable {
    let name: String
    let owner: TreatmentOptionOwner

    var id: String { name }
}
