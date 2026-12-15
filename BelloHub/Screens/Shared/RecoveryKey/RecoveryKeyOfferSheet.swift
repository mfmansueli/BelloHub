//
//  RecoveryKeyOfferSheet.swift
//  BelloHub
//

import SwiftUI

/// K11 and K13: the optional recovery key (D340, D344). Offered once at the end of the setup, and from Privacy and
/// security (K15, K16) any time. "Save to Passwords" shows iOS's own "Save password?" sheet (K12); nothing to write
/// down. Closing or "Not now" never asks again. The offer has the key's tile in the forms pink beside the close X, its
/// three points in one card and the key on its button (K11, FD-42).
struct RecoveryKeyOfferSheet: View {
    /// The user name iOS shows for the saved password: her business name.
    let businessName: String

    @Environment(RecoveryKeyManager.self) private var recoveryKey
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @State private var saved = false
    @State private var failed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if saved { savedContent } else { offer }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .presentationDetents([.large])
        .onDisappear { recoveryKey.answerOffer() }
    }

    private var offer: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack(alignment: .top) {
                IconTile(icon: .key, area: .forms, side: 60)
                    .accessibilityHidden(true)
                Spacer(minLength: Spacing.sm)
                closeButton
            }
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("recoveryKey.offer.title").font(Typography.title).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("recoveryKey.offer.title")
                Text("recoveryKey.offer.message").font(Typography.body).foregroundStyle(Palette.ink2)
            }
            KeyPointsCard(points: [
                .check("recoveryKey.offer.point1"), .check("recoveryKey.offer.point2"),
                .check("recoveryKey.offer.point3")
            ])
            if failed {
                Text("recoveryKey.offer.failed").font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("recoveryKey.offer.failed")
            }
            VStack(spacing: Spacing.sm) {
                Button { Task { await save() } } label: {
                    Label { Text("recoveryKey.offer.save") } icon: { Image(icon: .key) }
                }
                    .buttonStyle(.belloPrimary)
                    .disabled(recoveryKey.isSaving)
                    .accessibilityIdentifier("recoveryKey.saveButton")
                Button { dismiss() } label: { Text("recoveryKey.offer.notNow") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("recoveryKey.notNowButton")
            }
            FooterNote(text: "recoveryKey.offer.later", icon: .info)
        }
    }

    /// The round glass X of a sheet (K11), the same as `SheetHeader`'s: closing changes nothing, like "Not now".
    private var closeButton: some View {
        Button { dismiss() } label: {
            Image(icon: .close)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(Palette.ink)
                .frame(width: Spacing.lg, height: Spacing.lg)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .controlSize(.large)
        .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
        .accessibilityLabel(Text("common.close"))
        .keyboardShortcut(.cancelAction)
        .accessibilityIdentifier("recoveryKey.closeButton")
    }

    private var savedContent: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            SuccessSeal()
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("recoveryKey.saved.title").font(Typography.title).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("recoveryKey.saved.title")
                Text("recoveryKey.saved.message").font(Typography.body).foregroundStyle(Palette.ink2)
            }
            Button { dismiss() } label: { Text("recoveryKey.saved.done") }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("recoveryKey.doneButton")
            FooterNote(text: "recoveryKey.saved.otherDevices", icon: .cloud)
        }
    }

    private func save() async {
        let account = LocalizedStringResource(
            "recoveryKey.credentialUser", defaultValue: "\(businessName) · Bello Hub spare key"
        ).resolved(in: locale)
        saved = await recoveryKey.save(accountName: account)
        failed = !saved
    }
}
