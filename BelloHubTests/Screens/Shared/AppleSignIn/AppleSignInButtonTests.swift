//
//  AppleSignInButtonTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Sign in with Apple is a capsule as tall as the primary button (D114), so on Welcome, Sign in, Session expired and
/// Delete account it sits in the app's button hierarchy, with Reduce Transparency too; it is white on the dark page and
/// black on the light one, and its edge stands out from the page by 3:1 or more in every appearance.
@MainActor
@Suite("AppleSignInButton")
struct AppleSignInButtonTests {
    private func height(of view: some View, reduceTransparency: Bool = false) -> CGFloat {
        let view = view
            .environment(\.accessibilityOverrides, AccessibilityOverrides(reduceTransparency: reduceTransparency))
            .dynamicTypeSize(.large)
        return UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 335, height: CGFloat.infinity)).height
    }

    @Test("The Apple capsule is as tall as the primary button", arguments: [false, true])
    func matchesThePrimaryHeight(reduceTransparency: Bool) {
        let apple = height(
            of: AppleSignInButton(identifier: "test.apple", onRequest: { _ in }, onCompletion: { _ in }),
            reduceTransparency: reduceTransparency
        )
        let primary = height(
            of: Button {} label: { Text(verbatim: "Continue") }.buttonStyle(.belloPrimary),
            reduceTransparency: reduceTransparency
        )
        #expect(apple == BelloButtonStyle.standardHeight)
        #expect(abs(apple - primary) < 1, "Apple \(apple) pt, primary \(primary) pt")
        // The stand-in of a working sign-in takes the same room: the swap moves nothing.
        let working = height(
            of: AppleSignInProgress(identifier: "test.apple.progress"), reduceTransparency: reduceTransparency
        )
        #expect(working == apple, "working \(working) pt, Apple \(apple) pt")
    }

    @Test("White on the dark page, black on the light one, its edge 3:1 against the page", arguments: Appearance.all)
    func edgeStandsOutFromThePage(appearance: Appearance) {
        let scheme: ColorScheme = appearance.isDark ? .dark : .light
        #expect(AppleSignInButton.isWhite(in: scheme) == appearance.isDark)
        // Apple's two styles are pure white and pure black.
        let fill: Color = AppleSignInButton.isWhite(in: scheme) ? .white : .black
        let pair = ContrastPair(name: "Apple button on bg", foreground: fill, background: Palette.bg, minimum: 3)
        let ratio = pair.ratio(in: appearance)
        #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
    }

    @Test("While it works, the stand-in is Apple's color and its spinner reads on it", arguments: Appearance.all)
    func workingCapsuleKeepsTheLook(appearance: Appearance) {
        let scheme: ColorScheme = appearance.isDark ? .dark : .light
        let appleFill: Color = AppleSignInButton.isWhite(in: scheme) ? .white : .black
        // Same color as Apple's capsule: a ratio of 1 between them.
        let same = ContrastPair(
            name: "capsule vs Apple", foreground: AppleButtonPalette.fill, background: appleFill, minimum: 1
        )
        #expect(abs(same.ratio(in: appearance) - 1) < 0.01, "not Apple's color in \(appearance.testDescription)")
        // The spinner is a graphic that says something: 3:1 at least (WCAG 1.4.11); white on black is 21:1.
        let spinner = ContrastPair(
            name: "spinner on capsule", foreground: AppleButtonPalette.ink, background: AppleButtonPalette.fill,
            minimum: 3
        )
        let ratio = spinner.ratio(in: appearance)
        #expect(ratio >= spinner.minimum, "\(spinner.name) is \(ratio):1 in \(appearance.testDescription)")
        let edge = ContrastPair(
            name: "capsule on bg", foreground: AppleButtonPalette.fill, background: Palette.bg, minimum: 3
        )
        #expect(edge.ratio(in: appearance) >= edge.minimum, "\(edge.name) in \(appearance.testDescription)")
    }
}
