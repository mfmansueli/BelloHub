//
//  WelcomeFitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Welcome fits on one plane at the default text size (WELCOME-1, D114, D194): on a 390 x 844 iPhone the loop's stage,
/// its caption, the mark and the headline sit above Sign in with Apple in every localization, with the phone button
/// and without it, the stage nearly at full size; on an iPhone SE the stage gets smaller and nothing scrolls. Laid out
/// by SwiftUI with the app's fonts and each language's own fallback fonts (Arabic, Devanagari), in the same views the
/// screen shows, and decided by `WelcomeFit`, the rule the screen's layout uses.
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

    @Test("A 390 x 844 iPhone shows the loop nearly full size and never scrolls", arguments: AppLocalization.allCases)
    func loopFitsTheCommonScreen(localization: AppLocalization) {
        let width = Screen.iPhone390.contentWidth
        for offersPhone in [false, true] {
            let room = room(on: .iPhone390, localization: localization, offersPhone: offersPhone)
            let rest = height(of: intro, width: width, localization: localization)
            let natural = width * WelcomeLoopGeometry.height / WelcomeLoopGeometry.width
            let stage = WelcomeFit.stageHeight(natural: natural, rest: rest, room: room)
            #expect(
                stage >= 300,
                "\(localization.rawValue), phone \(offersPhone): a \(Int(stage)) pt stage over \(Int(rest)) pt of text"
            )
            #expect(WelcomeFit.height(natural: natural, rest: rest, room: room) == room, "it would scroll")
        }
    }

    /// Bold Text too: its heavier strokes are wider, and the caption may take one more line.
    @Test("An iPhone SE shows the loop and the headline without scrolling, with Bold Text too",
          arguments: AppLocalization.allCases)
    func loopFitsTheSmallestScreen(localization: AppLocalization) {
        let width = Screen.iPhoneSE.contentWidth
        let natural = width * WelcomeLoopGeometry.height / WelcomeLoopGeometry.width
        for weight in [LegibilityWeight.regular, .bold] {
            for offersPhone in [false, true] {
                let room = room(on: .iPhoneSE, localization: localization, offersPhone: offersPhone, weight: weight)
                let rest = height(of: intro, width: width, localization: localization, weight: weight)
                let bold = weight == .bold ? ", Bold Text" : ""
                #expect(
                    WelcomeFit.height(natural: natural, rest: rest, room: room) == room,
                    "\(localization.rawValue), phone \(offersPhone)\(bold): \(Int(rest)) pt of text in \(Int(room)) pt"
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

    // MARK: - Rule

    @Test("The stage keeps its natural size when it fits, and the spare height is shared under it and the text")
    func placementWithRoom() {
        let fitting = WelcomeFit.top + 400 + WelcomeFit.afterStage + 200 + WelcomeFit.bottom
        #expect(WelcomeFit.stageHeight(natural: 400, rest: 200, room: fitting + 40) == 400)
        let placement = WelcomeFit.placement(natural: 400, rest: 200, room: fitting + 40)
        #expect(placement == WelcomeFit.Placement(stageHeight: 400, restY: WelcomeFit.top + 400 + 16 + 20))
    }

    @Test("A short room shrinks the stage down to its minimum; past that the column grows and scrolls")
    func placementWithoutRoom() {
        let room = WelcomeFit.top + 300 + WelcomeFit.afterStage + 200 + WelcomeFit.bottom
        #expect(WelcomeFit.stageHeight(natural: 450, rest: 200, room: room) == 300)
        #expect(WelcomeFit.height(natural: 450, rest: 200, room: room) == room)
        #expect(WelcomeFit.stageHeight(natural: 450, rest: 600, room: room) == WelcomeFit.minimumStage)
        let tall = WelcomeFit.top + WelcomeFit.minimumStage + WelcomeFit.afterStage + 600 + WelcomeFit.bottom
        #expect(WelcomeFit.height(natural: 450, rest: 600, room: room) == tall)
        #expect(WelcomeFit.stageHeight(natural: 150, rest: 600, room: room) == 150, "never larger than natural")
    }

    // MARK: - Helpers

    /// The words under the stage, still (as Reduce Motion shows them).
    private var intro: some View {
        WelcomeIntro(viewModel: WelcomeLoopViewModel(), mode: .stills)
    }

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
