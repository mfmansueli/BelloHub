//
//  NameFold.swift
//  BelloHub
//

import Foundation

/// When two names are the same name: case, accents, width and the spaces around do not make another one ("Design de
/// sobrancelha" and "design de sobrancelha "). One owner for the setup's fold (`SetupFold`) and the "Same service
/// twice" and "Same tag twice" offers (D211).
enum NameFold {
    static func key(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }

    /// A service and a package with one name are two things; two services with one name are one.
    static func key(_ service: Service) -> String {
        "\(service.kind ?? .service)|\(key(service.name))"
    }
}
