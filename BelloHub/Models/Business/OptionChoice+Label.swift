//
//  OptionChoice+Label.swift
//  BelloHub
//

import Foundation

extension OptionChoice: Identifiable {
    var id: String { rawValue }

    /// What the service form's "The client picks" menu says.
    var label: LocalizedStringResource {
        switch self {
        case .one: LocalizedStringResource("services.options.choice.one", defaultValue: "Just one")
        case .oneOrMore: LocalizedStringResource("services.options.choice.oneOrMore", defaultValue: "One or more")
        }
    }
}
