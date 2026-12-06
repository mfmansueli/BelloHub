//
//  AddChoiceGroup.swift
//  BelloHub
//

import SwiftUI

/// One part of an Add sheet with a heading over its choices (D188 H2.1): "The client does it on her phone" and "You
/// keep it here" in Documents. A sheet with one untitled group is the plain list.
struct AddChoiceGroup: Identifiable {
    let id: String
    var title: Text?
    let choices: [AddChoice]
}
