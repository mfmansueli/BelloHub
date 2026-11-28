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
/// the same views the screen shows.
@MainActor
@Suite("Welcome fit")
struct WelcomeFitTests {
    struct Screen: CustomStringConvertible, Sendable {
        let name: String
        let size: CGSize
        let safeTop: CGFloat
        let safeBottom: CGFloat

        var description: String { name }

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
            let content = contentHeight(showsCard: true, on: .iPhone390, localization: localization)
            #expect(
                content <= room,
                "\(localization.rawValue), phone \(offersPhone): \(Int(content)) pt in \(Int(room)) pt"
            )
        }
    }

    @Test("An iPhone SE shows the four rows, with or without the sample record", arguments: AppLocalization.allCases)
    func rowsFitOnTheSmallestScreen(localization: AppLocalization) {
        for offersPhone in [false, true] {
            let room = room(on: .iPhoneSE, localization: localization, offersPhone: offersPhone)
            let content = contentHeight(showsCard: false, on: .iPhoneSE, localization: localization)
            #expect(
                content <= room,
                "\(localization.rawValue), phone \(offersPhone): \(Int(content)) pt in \(Int(room)) pt"
            )
        }
    }

    @Test("The sample record is what steps aside: it is taller than nothing and the rows stay")
    func recordStepsAsideNotTheRows() {
        let with = contentHeight(showsCard: true, on: .iPhoneSE, localization: .en)
        let without = contentHeight(showsCard: false, on: .iPhoneSE, localization: .en)
        #expect(with > without + Spacing.touchTarget)
    }

    // MARK: - Helpers

    /// The height left for the content: the screen minus its safe areas and the pinned buttons.
    private func room(on screen: Screen, localization: AppLocalization, offersPhone: Bool) -> CGFloat {
        let defaults = UserDefaults(suiteName: "WelcomeFitTests.\(UUID().uuidString)") ?? .standard
        let session = SessionService(provider: FakeAuthProvider(), defaults: defaults)
        let appleSignIn = AppleSignInViewModel(
            session: session, credentials: FakeAppleCredentialProvider(), onSignedIn: {}
        )
        let actions = height(
            of: WelcomeActions(appleSignIn: appleSignIn, offersPhone: offersPhone, onUsePhone: {}),
            width: screen.size.width, localization: localization
        )
        return screen.size.height - screen.safeTop - screen.safeBottom - actions
    }

    private func contentHeight(showsCard: Bool, on screen: Screen, localization: AppLocalization) -> CGFloat {
        height(of: WelcomeContent(showsCard: showsCard), width: screen.size.width, localization: localization)
    }

    /// The height `view` needs at `width`, at the default text size, in `localization`: what `ViewThatFits` compares
    /// with the height the screen has.
    private func height(of view: some View, width: CGFloat, localization: AppLocalization) -> CGFloat {
        FontRegistry.registerAll()
        let localized = view
            .environment(\.locale, localization.locale)
            .environment(\.layoutDirection, localization == .ar ? .rightToLeft : .leftToRight)
            .environment(\.dynamicTypeSize, .large)
            .environment(\.legibilityWeight, .regular)
        let controller = UIHostingController(rootView: localized)
        return controller.sizeThatFits(in: CGSize(width: width, height: CGFloat.infinity)).height
    }
}
