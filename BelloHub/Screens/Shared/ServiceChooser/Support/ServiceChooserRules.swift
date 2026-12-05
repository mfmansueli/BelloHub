//
//  ServiceChooserRules.swift
//  BelloHub
//

import Foundation

/// The rules of the service chooser (D182, D183) that have no UI: which services it offers and how a tap on an
/// option changes the choice. Blocks, the two-category rule and the search belong to `ServiceCategoryBlocks` and
/// `ServiceSearch`; what a choice means for the visit belongs to `ServiceOptionRules`. Pure.
enum ServiceChooserRules {
    /// The services a visit can be of: plain services, never a package (a package is booked as its service).
    static func offered(_ services: [Service]) -> [Service] {
        services.filter { !$0.isPackage }
    }

    /// The options after a tap on `option`: with "one" it replaces the choice; with "one or more" it toggles.
    static func toggling(_ option: UUID, in chosen: [UUID], of service: Service) -> [UUID] {
        guard ServiceOptionRules.choice(of: service) == .oneOrMore else { return [option] }
        let next = chosen.contains(option) ? chosen.filter { $0 != option } : chosen + [option]
        return ServiceOptionRules.chosen(next, of: service).map(\.id)
    }

    /// The value a form row shows for the choice: "Laser hair removal: Underarm + Upper lip".
    static func summary(of service: Service, options: [UUID]) -> String {
        ServiceOptionRules.composedName(service, chosen: ServiceOptionRules.chosen(options, of: service))
    }
}
