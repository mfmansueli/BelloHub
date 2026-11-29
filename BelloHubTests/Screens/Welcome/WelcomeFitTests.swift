//
//  WelcomeFitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Welcome fits on one plane at the default text size (WELCOME-1, D114): on a 390 x 844 iPhone the sample record, the
/// headline and the four rows sit above Sign in with Apple in every localization, with the phone button and without
/// it; on an iPhone SE the four rows always fit, and the sample record steps aside when there is no room for it, never
/// the rows. Laid out by SwiftUI with the app's fonts and each language's own fallback fonts (Arabic, Devanagari), in
/// the same views the screen shows, and decided by `WelcomeFit`, the rule the screen's layout uses.
@MainActor
@Suite("Welcome fit")
struct WelcomeFitTests {
    struct Screen: CustomStringConvertible, Sendable {
        let name: String
        let size: CGSize
        let safeTop: CGFloat
        let safeBottom: CGFloat

        var description: String { name }
        var contentWidth: CGFloat { size.width - 2 * Spacing.gutter }

        static let iPhoneSE = Screen(
            name: "iPhone SE", size: CGSize(width: 375, height: 667), safeTop: 20, safeBottom: 0
        )
        static let iPhone390 = Screen(
            name: "390 x 844", size: CGSize(width: 390, height: 844), safeTop: 47, safeBottom: 34
        )
    }

    @Test("A 390 x 844 iPhone shows the sample record and the four rows", arguments: AppLocalization.allCases)
    func recordAndRowsFit(localization: AppLocalization) {
        for offersPhone in [false, true] {
            let room = room(on: .iPhone390, localization: localization, offersPhone: offersPhone)
            let card = height(of: WelcomeSampleCard(), width: Screen.iPhone390.contentWidth, localization: localization)
            let rest = height(of: WelcomeIntro(), width: Screen.iPhone390.contentWidth, localization: localization)
            #expect(
                WelcomeFit.showsCard(card: card, rest: rest, room: room),
                "\(localization.rawValue), phone \(offersPhone): \(Int(card)) + \(Int(rest)) pt in \(Int(room)) pt"
            )
            #expect(WelcomeFit.height(card: card, rest: rest, room: room) == room, "it would scroll")
        }
    }

    /// Bold Text too: its heavier strokes are wider, and the rows must still never scroll at the default size.
    @Test("An iPhone SE shows the four rows without scrolling, with Bold Text too", arguments: AppLocalization.allCases)
    func rowsFitOnTheSmallestScreen(localization: AppLocalization) {
        let width = Screen.iPhoneSE.contentWidth
        for weight in [LegibilityWeight.regular, .bold] {
            for offersPhone in [false, true] {
                let room = room(on: .iPhoneSE, localization: localization, offersPhone: offersPhone, weight: weight)
                let card = height(of: WelcomeSampleCard(), width: width, localization: localization, weight: weight)
                let rest = height(of: WelcomeIntro(), width: width, localization: localization, weight: weight)
                let bold = weight == .bold ? ", Bold Text" : ""
                #expect(
                    WelcomeFit.height(card: card, rest: rest, room: room) == room,
                    "\(localization.rawValue), phone \(offersPhone)\(bold): \(Int(rest)) pt of rows in \(Int(room)) pt"
                )
            }
        }
    }

    @Test("The screen's column is as tall as the room at the default size, on both screens")
    func columnFillsTheRoom() {
        for screen in [Screen.iPhoneSE, .iPhone390] {
            let room = room(on: screen, localization: .en, offersPhone: true)
            let column = height(of: WelcomeContent(room: room), width: screen.size.width, localization: .en)
            // The hosting controller rounds to whole points.
            #expect(abs(column - room) < 1, "\(screen): \(column) pt for \(room) pt")
        }
    }

    /// Each row's line is one line on the narrowest screen, Bold Text included (the owner's row 2 names the photos
    /// the record would show, so it must never wrap away from them): the width a row leaves its words on an iPhone SE.
    @Test("Each row's line holds one line on an iPhone SE, with Bold Text too", arguments: AppLocalization.allCases)
    func rowLinesHoldOneLine(localization: AppLocalization) {
        let width = Screen.iPhoneSE.contentWidth - Spacing.touchTarget - Spacing.row
        for weight in [LegibilityWeight.regular, .bold] {
            let oneLine = height(of: Text(verbatim: "Ag").font(Typography.footnote), width: width,
                                 localization: localization, weight: weight)
            for feature in WelcomeFeature.allCases {
                let line = height(of: Text(feature.line).font(Typography.footnote), width: width,
                                  localization: localization, weight: weight)
                #expect(
                    line < oneLine * 1.5,
                    "\(feature.rawValue) in \(localization.rawValue)\(weight == .bold ? ", Bold Text" : ""): wraps"
                )
            }
        }
    }

    // MARK: - Rule

    @Test("The record shows only when it fits, and the spare height is shared under it and under the rows")
    func placementWithTheRecord() {
        let fitting = WelcomeFit.top + 200 + WelcomeFit.afterCard + 400 + WelcomeFit.bottom
        #expect(WelcomeFit.showsCard(card: 200, rest: 400, room: fitting))
        #expect(!WelcomeFit.showsCard(card: 200, rest: 400, room: fitting - 1))
        let placement = WelcomeFit.placement(card: 200, rest: 400, room: fitting + 40)
        #expect(placement == WelcomeFit.Placement(cardY: WelcomeFit.top, restY: WelcomeFit.top + 200 + 16 + 20))
    }

    @Test("Without the record the rows are centered, and past the room the column grows and scrolls")
    func placementWithoutTheRecord() {
        let rest: CGFloat = 400
        let room = WelcomeFit.top + rest + WelcomeFit.bottom + 60
        let placement = WelcomeFit.placement(card: 300, rest: rest, room: room)
        #expect(placement == WelcomeFit.Placement(cardY: nil, restY: WelcomeFit.top + 30))
        #expect(WelcomeFit.height(card: 300, rest: 900, room: room) == WelcomeFit.top + 900 + WelcomeFit.bottom)
        #expect(!WelcomeFit.showsCard(card: 0, rest: 0, room: 1000), "nothing measured yet: no record")
    }

    // MARK: - Helpers

    /// The height left for the content: the screen minus its safe areas and the pinned buttons.
    private func room(
        on screen: Screen, localization: AppLocalization, offersPhone: Bool, weight: LegibilityWeight = .regular
    ) -> CGFloat {
        let defaults = UserDefaults(suiteName: "WelcomeFitTests.\(UUID().uuidString)") ?? .standard
        let session = SessionService(provider: FakeAuthProvider(), defaults: defaults)
        let appleSignIn = AppleSignInViewModel(
            session: session, credentials: FakeAppleCredentialProvider(), onSignedIn: {}
        )
        let actions = height(
            of: WelcomeActions(appleSignIn: appleSignIn, offersPhone: offersPhone, onUsePhone: {}),
            width: screen.size.width, localization: localization, weight: weight
        )
        return screen.size.height - screen.safeTop - screen.safeBottom - actions
    }

    /// The height `view` needs at `width`, at the default text size, in `localization`.
    private func height(
        of view: some View, width: CGFloat, localization: AppLocalization, weight: LegibilityWeight = .regular
    ) -> CGFloat {
        FontRegistry.registerAll()
        let localized = view
            .environment(\.locale, localization.locale)
            .environment(\.layoutDirection, localization == .ar ? .rightToLeft : .leftToRight)
            .environment(\.dynamicTypeSize, .large)
            .environment(\.legibilityWeight, weight)
        let controller = UIHostingController(rootView: localized)
        return controller.sizeThatFits(in: CGSize(width: width, height: CGFloat.infinity)).height
    }
}
