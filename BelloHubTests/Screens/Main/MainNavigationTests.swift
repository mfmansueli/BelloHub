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

    @Test("Answers of several clients open the Clients list on To review, with nothing above it (D162)")
    func openClientsToReview() {
        let navigation = MainNavigation(selection: .home)
        navigation.openClientAbout(UUID())
        navigation.selection = .home

        navigation.openClientsToReview()

        #expect(navigation.selection == .clients && navigation.clientsPath.isEmpty)
        #expect(navigation.showsClientsToReview)
        navigation.reset()
        #expect(!navigation.showsClientsToReview)
    }

    @Test("See in About opens the client's record on About with the kept field, once (7F)")
    func openClientAboutMarksTheField() throws {
        let navigation = MainNavigation(selection: .home)

        navigation.openClientAbout(UUID(), fieldKey: "skinType")

        #expect(navigation.selection == .clients && navigation.clientsPath.count == 1)
        let asked = try #require(navigation.takeClientsSection())
        #expect(asked.section == .info && asked.fieldKey == "skinType")
        #expect(navigation.takeClientsSection() == nil, "the next client opens on her usual section")

        navigation.openClientAbout(UUID())
        #expect(navigation.takeClientsSection()?.fieldKey == nil, "a field is never left over from the last client")
    }
}
