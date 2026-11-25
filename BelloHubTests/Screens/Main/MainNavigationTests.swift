//
//  MainNavigationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import SwiftUI
import Testing

/// The one router: PRIV-03 takes her from Privacy to one client's Edit, over that client's profile.
@MainActor
@Suite("MainNavigation")
struct MainNavigationTests {
    @Test("A client's Edit opens on the Clients tab with the profile under it")
    func openClientEdit() {
        let navigation = MainNavigation(selection: .more)
        navigation.morePath = [.privacy]

        navigation.openClientEdit(UUID())

        #expect(navigation.selection == .clients)
        #expect(navigation.clientsPath.count == 2, "profile, then Edit: Back lands on the profile")
        #expect(navigation.morePath == [.privacy], "More keeps its place for when she comes back")
    }
}
