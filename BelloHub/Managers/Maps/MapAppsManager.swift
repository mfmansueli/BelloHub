//
//  MapAppsManager.swift
//  BelloHub
//

import Foundation
import UIKit

/// The real thing: `canOpenURL` answers only for the schemes Config/App-Info.plist lists
/// (`LSApplicationQueriesSchemes`: comgooglemaps, waze), which is all it is asked about.
@MainActor
final class MapAppsManager: MapAppsOpening {
    func isInstalled(_ app: MapApp) -> Bool {
        guard let scheme = app.queryScheme else { return true }
        guard let url = URL(string: "\(scheme)://") else { return false }
        return UIApplication.shared.canOpenURL(url)
    }

    func open(_ url: URL) async -> Bool {
        await UIApplication.shared.open(url)
    }
}
