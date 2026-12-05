//
//  Service+Kind.swift
//  BelloHub
//

import Foundation

extension Service {
    /// A package (D184): a number of sessions of another service. It is never booked as a visit of its own, so the
    /// lists that offer a service for a visit leave it out.
    var isPackage: Bool { kind == .package }
}
