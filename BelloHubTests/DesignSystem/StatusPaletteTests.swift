//
//  StatusPaletteTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing
import UIKit

/// Differentiate Without Color (accessibility-parity.md item 3): every status has its own shape.
@Suite("StatusPalette")
struct StatusPaletteTests {
    @Test("Every status has its own symbol, so two statuses never differ by color alone")
    func symbolsAreDistinct() {
        let symbols = StatusPalette.all.map(\.style.symbol)

        #expect(Set(symbols).count == symbols.count)
    }

    @Test("Every status symbol is a real SF Symbol")
    func symbolsExist() {
        for (name, style) in StatusPalette.all {
            #expect(UIImage(systemName: style.symbol.symbolName) != nil, "\(name): \(style.symbol.symbolName)")
        }
    }
}
