//
//  View+Typography.swift
//  BelloHub
//

import SwiftUI

private struct TypographyModifier: ViewModifier {
    let token: TypographyToken
    @Environment(\.typographyLegibilityWeight) private var legibilityWeight

    func body(content: Content) -> some View {
        content.font(token.font(legibilityWeight: legibilityWeight))
    }
}

extension View {
    /// Sets a style of the type scale (`.font(Typography.body)`), resolved against Bold Text: the system bolds only
    /// its own fonts, so custom fonts must do it themselves (Apple HIG, D34). Being a view modifier, it returns a view,
    /// not a `Text`: inside `Text` concatenation use `token.font(legibilityWeight:)` with the environment's
    /// `typographyLegibilityWeight`.
    func font(_ token: TypographyToken) -> some View {
        modifier(TypographyModifier(token: token))
    }
}
