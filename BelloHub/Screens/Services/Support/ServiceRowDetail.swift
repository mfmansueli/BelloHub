//
//  ServiceRowDetail.swift
//  BelloHub
//

import Foundation

/// What a lean service row says before its price (D182): the length of a plain service, how many options one with
/// options has (each has its own length), or how many sessions a package has. Pure.
enum ServiceRowDetail: Equatable, Sendable {
    case minutes(Int)
    case options(Int)
    case sessions(Int)

    init(_ service: Service) {
        if service.isPackage, let terms = service.package {
            self = .sessions(terms.sessions)
        } else if ServiceOptionRules.hasOptions(service) {
            self = .options(ServiceOptionRules.options(of: service).count)
        } else {
            self = .minutes(service.durationMinutes)
        }
    }
}
