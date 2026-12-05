//
//  AddChoice.swift
//  BelloHub
//

import SwiftUI

/// One thing a section's "+ Add" offers: its words, the picture that leads it when the section's rows have one, and
/// what it opens.
struct AddChoice: Identifiable {
    struct Picture {
        let icon: Icon
        let area: IconTile.Area
    }

    let id: String
    let title: Text
    var detail: Text?
    var picture: Picture?
    let perform: () -> Void
}
