//
//  MapAppTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D236: "Open in Maps" offers Apple Maps always and the others when installed, each on the address text alone.
@Suite("MapApp")
struct MapAppTests {
    @Test("Apple Maps always; Google Maps and Waze only when installed, in that order")
    func offered() {
        #expect(MapApp.offered { _ in false } == [.apple])
        #expect(MapApp.offered { _ in true } == [.apple, .google, .waze])
        #expect(MapApp.offered { $0 == .waze } == [.apple, .waze])
    }

    @Test("Each link carries the encoded address and nothing else")
    func links() {
        let query = "Rua das Flores 120, São Paulo, Brazil"
        #expect(MapApp.apple.url(for: query)?.absoluteString.hasPrefix("https://maps.apple.com/?address=Rua") == true)
        #expect(MapApp.google.url(for: query)?.scheme == "comgooglemaps")
        #expect(MapApp.waze.url(for: query)?.absoluteString.contains("navigate=yes") == true)
        #expect(MapApp.apple.queryScheme == nil && MapApp.google.queryScheme == "comgooglemaps")
    }
}
