//
//  CredentialsPreviewSheet.swift
//  BelloHub
//

import SwiftUI

/// "See how it looks to clients": what her booking page shows under Training and credentials, in a sheet. When the page
/// switch is off it says so instead of showing what clients cannot see. Read-only.
struct CredentialsPreviewSheet: View {
    let trainings: [Credential]
    let registration: Credential?
    let showsOnPage: Bool
    /// "Senac SP · 2019", in her language.
    let details: (Credential) -> String

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Statuses, not warnings (D125): a line, no box.
                    if !showsOnPage {
                        StatusLine(text: Text("credentials.preview.hidden"), icon: .info)
                            .accessibilityIdentifier("credentialsPreview.hidden")
                    } else if trainings.isEmpty && registration == nil {
                        StatusLine(text: Text("credentials.preview.empty"), icon: .info)
                            .accessibilityIdentifier("credentialsPreview.empty")
                    } else {
                        pageCard
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("credentials.preview.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { dismiss() }
                        .accessibilityIdentifier("credentialsPreview.doneButton")
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .presentationDetents([.large])
    }

    /// The card the booking page draws: a heading, each course, then the registration.
    private var pageCard: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("credentials.title").font(Typography.section).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(trainings) { credential in
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: credential.title).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    let line = details(credential)
                    if !line.isEmpty {
                        Text(spoken: line, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            if let number = registration?.registrationNumber {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("credentials.registration.title").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text(verbatim: number).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityIdentifier("credentialsPreview.card")
    }
}
