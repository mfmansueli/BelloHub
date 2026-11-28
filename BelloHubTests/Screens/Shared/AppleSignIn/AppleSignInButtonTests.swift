//
//  AppleSignInButtonTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Sign in with Apple is a capsule as tall as the primary button (D114), so on Welcome, Sign in, Session expired and
/// Delete account it sits in the app's button hierarchy, with Reduce Transparency too.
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
    }
}
