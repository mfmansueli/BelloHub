//
//  MistEnvironmentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The one switch of the plain page (D172): with the mist not allowed, every screen that says it is on the mist reads
/// as on the plain page, so its words take the tokens measured on `Palette.bg`.
@MainActor
@Suite("Mist environment")
struct MistEnvironmentTests {
    @Test("By default the mist is allowed and nothing is on it")
    func defaults() {
        let values = EnvironmentValues()
        #expect(values.allowsMist)
        #expect(!values.isOnMist)
    }

    @Test("A screen on the mist reads as on the mist while the mist is allowed")
    func onMistWhileAllowed() {
        var values = EnvironmentValues()
        values.isOnMist = true
        #expect(values.isOnMist)
    }

    @Test("With the plain page chosen, a screen on the mist reads as on the plain page")
    func plainPageTurnsItOff() {
        var values = EnvironmentValues()
        values.isOnMist = true
        values.allowsMist = false
        #expect(!values.isOnMist)
        // Choosing the mist again gives the screen back what it asked for.
        values.allowsMist = true
        #expect(values.isOnMist)
    }

    @Test("A card that turns the mist off stays off whatever the choice")
    func cardsStayOff() {
        var values = EnvironmentValues()
        values.isOnMist = true
        values.isOnMist = false
        #expect(!values.isOnMist)
    }
}
