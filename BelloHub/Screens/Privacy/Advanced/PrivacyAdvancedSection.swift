//
//  PrivacyAdvancedSection.swift
//  BelloHub
//

import SwiftUI

/// Advanced, at the end of Privacy and out of the everyday path (D63): the optional backup key and, while the vault is
/// open and the app has a booking server, "Replace form key" for the day she thinks someone else has it. Neither has a
/// status or a warning of its own.
struct PrivacyAdvancedSection: View {
    @State private var inboxKey: InboxKeyViewModel?
    @State private var confirmsReplace = false

    @Environment(\.locale) private var locale

    /// Shown only with a form key to replace (the vault is unlocked).
    private let showsReplace: Bool

    init(publishing: PublishingService?, showsReplace: Bool) {
        _inboxKey = State(initialValue: publishing.map { InboxKeyViewModel(publishing: $0) })
        self.showsReplace = showsReplace
    }

    var body: some View {
        SettingsSection(title: "privacy.section.advanced") {
            VStack(alignment: .leading, spacing: Spacing.row) {
                ListCard(dividerInset: 72) {
                    NavigationLink(value: MoreRoute.recoveryKey) {
                        MoreRow(
                            icon: .key, tint: .neutral, title: Text("privacy.recoveryKey"),
                            subtitle: Text("privacy.recoveryKey.subtitle"), showsChevron: true
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("privacy.recoveryKeyRow")
                    if showsReplace, let inboxKey {
                        replaceRow(inboxKey)
                    }
                }
                if showsReplace, let inboxKey {
                    feedback(inboxKey)
                }
            }
        }
    }

    // MARK: - Replace form key

    private func replaceRow(_ model: InboxKeyViewModel) -> some View {
        Button { confirmsReplace = true } label: {
            HStack(spacing: Spacing.row) {
                MoreRow(
                    icon: .repeatArrows, tint: .neutral, title: Text("privacy.inboxKey.replace"),
                    subtitle: Text("privacy.inboxKey.replace.subtitle")
                )
                if model.isReplacing {
                    ProgressView()
                        .accessibilityLabel(Text("privacy.inboxKey.replacing"))
                        .padding(.trailing, Spacing.md)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(model.isReplacing)
        .accessibilityIdentifier("privacy.replaceInboxKeyRow")
        .confirmationDialog(
            Text("privacy.inboxKey.replace.confirm.title"), isPresented: $confirmsReplace, titleVisibility: .visible
        ) {
            Button(role: .destructive) { model.replace() } label: { Text("privacy.inboxKey.replace.confirm.button") }
                .accessibilityIdentifier("privacy.replaceInboxKeyConfirmButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        } message: {
            Text("privacy.inboxKey.replace.confirm.message")
        }
    }

    @ViewBuilder
    private func feedback(_ model: InboxKeyViewModel) -> some View {
        if let message = model.errorMessage {
            ErrorNotice(message: message).accessibilityIdentifier("privacy.replaceInboxKeyError")
        } else if let keyID = model.replacedKeyID {
            Text(replacedLine(keyID))
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("privacy.replaceInboxKeyDone")
        }
    }

    /// "Form key replaced. Your booking form now shows Qx9fT2mA7Hk at the bottom."
    private func replacedLine(_ keyID: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "privacy.inboxKey.replaced",
            defaultValue: "Form key replaced. Your booking form now shows \(keyID) at the bottom."
        ).localized(in: locale)
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            PrivacyAdvancedSection(publishing: .preview, showsReplace: true).padding()
        }
    }
}
