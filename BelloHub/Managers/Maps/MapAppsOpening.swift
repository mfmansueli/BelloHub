//
//  MapAppsOpening.swift
//  BelloHub
//

import Foundation

/// D236: which map apps this iPhone has, and opening one on an address. Behind a protocol so the visit's screen is
/// tested without the system.
@MainActor
protocol MapAppsOpening: AnyObject {
    func isInstalled(_ app: MapApp) -> Bool
    /// False when the system could not open it.
    func open(_ url: URL) async -> Bool
}
