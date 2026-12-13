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

    var body: some View {
        // In a scroll view so the words never clip at the accessibility sizes in the medium detent (W8 audit, AX5).
        ScrollView {
            content
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.medium, .large])
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text(notice == .refused ? "deviceAccess.refused.title" : "devices.removedHere.title")
                .font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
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
