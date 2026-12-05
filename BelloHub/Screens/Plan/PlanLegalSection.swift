//
//  PlanLegalSection.swift
//  BelloHub
//

import SwiftUI

/// The foot of Plan under "Start Pro" (D178): one trust line ("Cancel anytime · Billed by Apple"), one row of links
/// (Restore purchases, the Terms of Use and the Privacy Policy: the texts bundled with the app, in her language; the
/// same pages as on the website), then, small and last, what App Review 3.1.2 asks next to an auto-renewing
/// subscription (billed by Apple, renews automatically at the price shown until she cancels, how and when to cancel).
/// The row stacks when it does not fit.
struct PlanLegalSection: View {
    let errorMessage: String?
    /// While a purchase or a restore runs, Restore waits.
    let isBusy: Bool
    let onRestore: () -> Void
    let onOpen: (LegalNotice) -> Void

    @Environment(\.locale) private var locale

    private static let dotSide: CGFloat = 3

    var body: some View {
        VStack(spacing: Spacing.xs) {
            // Shown with its " · ", read with the language's own pause instead ("Cancel anytime, Billed by Apple").
            Text(spoken: LocalizedStringResource("plan.trust"), locale: locale)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("plan.trust")
            // One row that stacks in place (`FittingRow`): the same links at every size, the dots only side by side.
            FittingRow(spacing: Spacing.xs) {
                restore
                dot
                terms
                dot
                privacy
            }
            // A link that failed to open is the same card as every other failure (D125), not a bare coral line.
            if let errorMessage {
                ErrorNotice(message: errorMessage)
                    .accessibilityIdentifier("plan.legal.error")
            }
            Text("plan.legal.billing")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.xs)
                .accessibilityIdentifier("plan.legal.renewal")
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Links

    private var restore: some View {
        Button(action: onRestore) { Text("plan.restore") }
            .buttonStyle(.belloLink)
            .disabled(isBusy)
            .accessibilityIdentifier("plan.restoreButton")
    }

    private var terms: some View {
        link("plan.legal.terms", notice: .termsAndDPA, identifier: "plan.legal.termsButton")
    }

    private var privacy: some View {
        link("plan.legal.privacy", notice: .privacyPolicy, identifier: "plan.legal.privacyButton")
    }

    private func link(_ title: LocalizedStringKey, notice: LegalNotice, identifier: String) -> some View {
        Button { onOpen(notice) } label: { Text(title) }
            .buttonStyle(.belloLink)
            .accessibilityAddTraits(.isLink)
            .accessibilityIdentifier(identifier)
    }

    /// The separator between two links: decoration, so VoiceOver skips it. A maximum frame, so it draws nothing when
    /// the row stacks and offers it no room.
    private var dot: some View {
        Circle().fill(Palette.ink3).frame(maxWidth: Self.dotSide, maxHeight: Self.dotSide)
            .fittingRowSeparator()
            .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview {
    PlanLegalSection(errorMessage: nil, isBusy: false, onRestore: {}, onOpen: { _ in })
        .padding()
        .background(Palette.bg)
}
#endif
