//
//  ConsentSource+Title.swift
//  BelloHub
//

import Foundation

extension ConsentSource {
    /// "Paper", "Link" or "In person": how the consent was signed, on its row and in its copy.
    var title: LocalizedStringResource {
        switch self {
        case .paper: "consent.source.paper"
        case .link: "consent.source.link"
        case .inPerson: "consent.source.inPerson"
        }
    }
}
