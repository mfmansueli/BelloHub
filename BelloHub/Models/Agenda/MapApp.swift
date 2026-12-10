//
//  MapApp.swift
//  BelloHub
//

import Foundation

/// D236: where "Open in Maps" can take her for a home visit. Apple Maps always; Google Maps and Waze only when they are
/// on this iPhone (`MapAppsManager` asks the system, through the schemes listed in Config/App-Info.plist). The links
/// carry only the address text, built on this iPhone: nothing is looked up before she taps.
enum MapApp: String, CaseIterable, Identifiable, Sendable {
    case apple
    case google
    case waze

    var id: String { rawValue }

    /// The app's own name (a brand, the same in every language).
    var label: LocalizedStringResource {
        switch self {
        case .apple: LocalizedStringResource("maps.app.apple", defaultValue: "Apple Maps")
        case .google: LocalizedStringResource("maps.app.google", defaultValue: "Google Maps")
        case .waze: LocalizedStringResource("maps.app.waze", defaultValue: "Waze")
        }
    }

    /// The scheme the system is asked about; nil for Apple Maps, which every iPhone has.
    var queryScheme: String? {
        switch self {
        case .apple: nil
        case .google: "comgooglemaps"
        case .waze: "waze"
        }
    }

    /// The link that opens the app on `query`; Waze starts the route at once, the others show the place.
    func url(for query: String) -> URL? {
        let text = MessageLinks.encoded(query)
        return switch self {
        case .apple: URL(string: "https://maps.apple.com/?address=\(text)")
        case .google: URL(string: "comgooglemaps://?q=\(text)")
        case .waze: URL(string: "waze://?q=\(text)&navigate=yes")
        }
    }

    /// The apps offered, in this order, given which are installed.
    static func offered(installed: (MapApp) -> Bool) -> [MapApp] {
        allCases.filter { $0 == .apple || installed($0) }
    }
}
