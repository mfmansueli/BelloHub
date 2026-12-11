//
//  ClientModeConsentView.swift
//  BelloHub
//

import SwiftUI

/// A consent in client mode (F9e): her words (or her document's pages, with initials when she asks), the tick, her
/// image-use tick when she wrote one, the full name, and "Signature and selfie", a row that opens the signature's own
/// screen. "Sign" stays dimmed, with one line that says what is missing, until everything is done (D240).
struct ClientModeConsentView: View {
    let viewModel: ClientModeViewModel
    @Environment(\.locale) private var locale

    private var form: CustomForm { viewModel.request.form }

    var body: some View {
        ScrollView {
            if let consent = viewModel.consent {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    header
                    words(consent)
                    choices(consent)
                    BelloTextField(
                        title: "clientMode.fullName", text: name, prompt: "clientMode.fullName.prompt",
                        isSensitive: true, identifier: "clientMode.name"
                    )
                    .textContentType(.name)
                    ClientModeSignatureRow(
                        drawing: viewModel.consentState.drawing, selfie: viewModel.consentState.selfie,
                        asksSelfie: consent.asksSelfie, onSign: { viewModel.openSignature(.consent) },
                        onRedoSelfie: viewModel.redoSelfie
                    )
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .onScrollPhaseChange { _, _ in viewModel.noteActivity() }
        .accessibilityIdentifier("clientMode.consent")
        .safeAreaInset(edge: .bottom) { footer }
    }

    // MARK: - Parts

    private var header: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if form.version > 1 {
                Text(verbatim: FormLinkWords.version(form.version, locale: locale))
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
            }
            WordFitTitle(text: form.title)
                .accessibilityIdentifier("clientMode.consent.title")
        }
    }

    @ViewBuilder
    private func words(_ consent: FormConsentText) -> some View {
        if let attachment = consent.attachment {
            VStack(spacing: Spacing.md) {
                ForEach(Array(attachment.pages.enumerated()), id: \.offset) { index, page in
                    ClientModeConsentPage(
                        viewModel: viewModel, page: page, index: index, total: attachment.pages.count,
                        asksInitials: consent.asksInitials
                    )
                }
            }
        }
        if !consent.text.isEmpty {
            Text(verbatim: consent.text)
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.md)
                .belloCard()
                .accessibilityIdentifier("clientMode.consent.text")
        }
    }

    /// The ticks she signs for sit together in one card at body size (F9e, #14): the act is no longer the smallest
    /// text on the screen.
    private func choices(_ consent: FormConsentText) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ticks(consent)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .belloCard()
    }

    @ViewBuilder
    private func ticks(_ consent: FormConsentText) -> some View {
        TickBoxRow(
            text: Text("clientMode.agree"),
            isOn: Binding { viewModel.consentState.agrees } set: { viewModel.setAgrees($0) },
            identifier: "clientMode.agree", isProminent: true
        )
        if let imageUse = consent.imageUse {
            TickBoxRow(
                text: Text(spoken: LocalizedStringResource(
                    "clientMode.imageUse", defaultValue: "\(imageUse) (optional)"
                ), locale: locale),
                isOn: Binding { viewModel.consentState.allowsImageUse } set: { viewModel.setAllowsImageUse($0) },
                identifier: "clientMode.imageUse", isProminent: true
            )
        }
    }

    private var footer: some View {
        ClientModeFooter(
            title: "clientMode.sign", identifier: "clientMode.sign", isEnabled: viewModel.canSign,
            isBusy: viewModel.saveState == .saving
        ) {
            Task { await viewModel.sign() }
        } below: {
            if viewModel.saveState == .failed {
                ErrorNotice(
                    message: LocalizedStringResource("clientMode.saveFailed").resolved(in: locale),
                    actionTitle: "health.retry", action: { Task { await viewModel.retrySave() } }
                )
                .accessibilityIdentifier("clientMode.saveFailed")
            } else if !viewModel.missing.isEmpty {
                Text(verbatim: missingLine)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("clientMode.missing")
            }
        }
    }

    // MARK: - Words

    private var name: Binding<String> {
        Binding { viewModel.consentState.name } set: { viewModel.setName($0) }
    }

    /// "Still needed: the signature and the selfie."
    private var missingLine: String {
        let items = viewModel.missing.map { $0.words.resolved(in: locale) }
        return LocalizedStringResource(
            "clientMode.missing", defaultValue: "Still needed: \(items.formatted(.list(type: .and).locale(locale)))."
        ).resolved(in: locale)
    }
}
