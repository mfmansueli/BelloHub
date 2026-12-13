//
//  RecoveryKeyEntrySheet.swift
//  BelloHub
//

import SwiftUI

/// K14: her recovery key, filled by AutoFill from Passwords (no keyboard of our own, no paste button). The field is
/// cleared right after each try and the text is never kept (security checklist 8); the key opens the app only if it is
/// the account's and opens her records (checklist 7).
struct RecoveryKeyEntrySheet: View {
    @Environment(DeviceApprovalService.self) private var devices
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var isChecking = false
    @State private var isWrong = false
    @FocusState private var isFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // The title is part of the page, not the bar: "Use recovery key" is too long for an inline title in
                    // German, and wraps here instead.
                    Text("recoveryKey.use.title").font(Typography.title).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("recoveryKey.use.message").font(Typography.body).foregroundStyle(Palette.ink2)
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("recoveryKey.use.field").font(Typography.footnoteStrong).foregroundStyle(Palette.ink2)
                        SecureField(text: $text) { Text("recoveryKey.use.field") }
                            .textContentType(.password)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .focused($isFocused)
                            .font(Typography.body.monospacedDigit())
                            .padding(Spacing.md)
                            .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.input))
                            .overlay(RoundedRectangle(cornerRadius: Radius.input).stroke(Palette.fieldBorder))
                            .onSubmit(open)
                            .accessibilityIdentifier("recoveryKey.field")
                        if isWrong {
                            Text("recoveryKey.use.wrong").font(Typography.footnote).foregroundStyle(Palette.coralText)
                                .accessibilityIdentifier("recoveryKey.wrong")
                        }
                    }
                    FooterNote(text: "recoveryKey.use.otherDevices", icon: .key)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: open) { Text("recoveryKey.use.open") }
                    .buttonStyle(.belloPrimary)
                    .disabled(text.isEmpty || isChecking)
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.bottom, Spacing.md)
                    .accessibilityIdentifier("recoveryKey.openButton")
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() } label: { Text("common.cancel") }
                        .accessibilityIdentifier("recoveryKey.cancelButton")
                }
            }
        }
        .onAppear { isFocused = true }
    }

    private func open() {
        guard !text.isEmpty, !isChecking else { return }
        let entered = text
        text = ""
        isChecking = true
        Task {
            let opened = await devices.useRecoveryKey(entered)
            isChecking = false
            isWrong = !opened
            if opened { dismiss() }
        }
    }
}
