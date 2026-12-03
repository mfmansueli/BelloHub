//
//  HomeContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Every text pair Home, Alerts, Follow-ups, Win back, the reminders list and the client message sheet draw, measured
/// in every appearance (CLAUDE.md section 5). The hero's own pairs are in `HeroContrastTests`.
@Suite("Home screens contrast")
struct HomeContrastTests {
    private static let text: [ContrastPair] = [
        ContrastPair(name: "greeting, names and titles: ink on the screen", foreground: Palette.ink,
                     background: Palette.bg, minimum: 4.5),
        ContrastPair(name: "date, subtitles and services: ink2 on the screen", foreground: Palette.ink2,
                     background: Palette.bg, minimum: 4.5),
        ContrastPair(name: "names on a card: ink on the surface", foreground: Palette.ink,
                     background: Palette.surface, minimum: 4.5),
        ContrastPair(name: "services and times on a card: ink2 on the surface", foreground: Palette.ink2,
                     background: Palette.surface, minimum: 4.5),
        ContrastPair(name: "visits left today: roseDeepText on the screen", foreground: Palette.roseDeepText,
                     background: Palette.bg, minimum: 4.5),
        ContrastPair(name: "view follow-ups link: roseText on the surface", foreground: Palette.roseText,
                     background: Palette.surface, minimum: 4.5),
        ContrastPair(name: "win-back strip: peachText on peachWash", foreground: Palette.peachText,
                     background: Palette.peachWash, minimum: 4.5),
        ContrastPair(name: "reminder opened and message sent: sageText on the surface", foreground: Palette.sageText,
                     background: Palette.surface, minimum: 4.5),
        ContrastPair(name: "message sent notice: sageText on the screen", foreground: Palette.sageText,
                     background: Palette.bg, minimum: 4.5),
        ContrastPair(name: "New appointment: onAction on action", foreground: Palette.onAction,
                     background: Palette.action, minimum: 4.5),
        // Words on the mist are `MistContrastTests`'; these are what sits on a surface of its own there.
        ContrastPair(name: "offer links: roseDeepText on the surface", foreground: Palette.roseDeepText,
                     background: Palette.surface, minimum: 4.5),
        ContrastPair(name: "counts and the until chip: ink on neutralWash", foreground: Palette.ink,
                     background: Palette.neutralWash, minimum: 4.5),
        ContrastPair(name: "second link of an offer: ink on the surface", foreground: Palette.ink,
                     background: Palette.surface, minimum: 4.5),
        ContrastPair(name: "more notices: ink on roundFill", foreground: Palette.ink,
                     background: Palette.roundFill, minimum: 4.5)
    ]

    private static let parts: [ContrastPair] = [
        ContrastPair(name: "more of a follow-up: ink2 on neutralWash", foreground: Palette.ink2,
                     background: Palette.neutralWash, minimum: 3),
        ContrastPair(name: "failed page offer's mark: coralText on coralBg", foreground: Palette.coralText,
                     background: Palette.coralBg, minimum: 3),
        ContrastPair(name: "chevrons: ink3 on the surface", foreground: Palette.ink3,
                     background: Palette.surface, minimum: 3)
    ]

    @Test("Every text pair the home screens draw reaches 4.5:1 in every appearance", arguments: Appearance.all)
    @MainActor
    func textIsReadable(appearance: Appearance) {
        for pair in Self.text {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    @Test("Every part and icon reaches 3:1 in every appearance", arguments: Appearance.all)
    @MainActor
    func partsAreVisible(appearance: Appearance) {
        for pair in Self.parts {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }
}
