//
//  PlanLegalSection.swift
//  BelloHub
//

import SwiftUI

/// What App Review 3.1.2 asks next to an auto-renewing subscription, on the Plan screen and the paywall: that the plan
/// renews automatically at the price shown until she cancels, and links to the Terms of Use and the Privacy Policy
/// (the texts bundled with the app, in her language; the same pages as on the website).
struct PlanLegalSection: View {
    let errorMessage: String?
    let onOpen: (LegalNotice) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("plan.legal.renewal")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("plan.legal.renewal")
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.xs) { links }
                VStack(alignment: .leading, spacing: 0) { links }
            }
            // The links' inner padding (room for the Show Borders outline) reaches into the margin, so their words
            // still line up with the renewal text above.
            .padding(.horizontal, -Spacing.row)
            if let errorMessage {
                Text(verbatim: errorMessage).font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("plan.legal.error")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var links: some View {
        link("plan.legal.terms", notice: .termsAndDPA, identifier: "plan.legal.termsButton")
        link("plan.legal.privacy", notice: .privacyPolicy, identifier: "plan.legal.privacyButton")
    }

    private func link(_ title: LocalizedStringKey, notice: LegalNotice, identifier: String) -> some View {
        // A plain button answers only where it draws: the shape makes the whole 44 pt frame the target, not the 19 pt
        // line of text (F2-19).
        Button { onOpen(notice) } label: {
            Text(title)
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.roseText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Spacing.row)
                .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .buttonShapeOutline()
        .accessibilityAddTraits(.isLink)
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    PlanLegalSection(errorMessage: nil, onOpen: { _ in }).padding().background(Palette.bg)
}
#endif
