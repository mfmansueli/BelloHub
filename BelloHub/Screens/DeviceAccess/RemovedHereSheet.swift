//
//  RemovedHereSheet.swift
//  BelloHub
//

import SwiftUI

/// Welcome, once, after this iPhone left her account on another device's word: K21 after "It's not me", or the removed
/// notice after "Remove device" (D345). Its copy of her records was dropped here only; signing in again brings them
/// back from her iCloud.
struct RemovedHereSheet: View {
    let notice: RemovedHereNotice

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Full height at the accessibility sizes: the medium detent showed only the title and half a sentence at AX5,
    /// and iOS draws a sheet at that height a little scaled down, so the audit read the whole one-line title as
    /// clipped (W8 audit, "Not approved").
    private var detents: Set<PresentationDetent> {
        dynamicTypeSize.isAccessibilitySize ? [.large] : [.medium, .large]
    }

    var body: some View {
        // In a scroll view so the words scroll instead of clipping when the text is large.
        ScrollView {
            content
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents(detents)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text(notice == .refused ? "deviceAccess.refused.title" : "devices.removedHere.title")
                .font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("removedHere.title")
            Text(notice == .refused ? "deviceAccess.refused.message" : "devices.removedHere.message")
                .font(Typography.body).foregroundStyle(Palette.ink2)
            if notice == .refused {
                Text("deviceAccess.refused.mistake").font(Typography.body).foregroundStyle(Palette.ink2)
            }
            Button { dismiss() } label: { Text("deviceAccess.refused.signIn") }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("removedHere.signInButton")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
