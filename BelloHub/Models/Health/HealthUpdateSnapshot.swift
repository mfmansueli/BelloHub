//
//  HealthUpdateSnapshot.swift
//  BelloHub
//

import Foundation

/// What asking the health form again in person takes (D252, "Update here"): the form she asks today, its words in
/// the language on screen, and the client's last answers (nil when she has none).
struct HealthUpdateSnapshot: Sendable {
    let template: HealthFormTemplate
    let catalog: HealthFormCatalog
    let last: HealthForm?
}
