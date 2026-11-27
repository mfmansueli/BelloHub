//
//  ImportResultView.swift
//  BelloHub
//

import SwiftUI

/// The last step: how many were imported, how many were skipped and why, and what the free registrations left out with
/// the way to the paywall (D42). "View clients" opens the list. The "Send my booking link" invitation of the prototype
/// waits for the booking link (S8) and WhatsApp (S6), so it is not here.
struct ImportResultView: View {
    let viewModel: ImportClientsViewModel
    let term: ClientTerm
    let onViewClients: () -> Void
    @Environment(\.locale) private var locale
    @Environment(ToastService.self) private var toasts: ToastService?

    private var result: ClientImportResult { viewModel.result ?? ClientImportResult() }

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                hero
                if result.duplicates > 0 || result.malformed > 0 { details }
                if result.blocked > 0 { paywallOffer }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.lg)
            .padding(.bottom, Spacing.lg)
        }
        .background(Palette.bg)
        .safeAreaInset(edge: .bottom) { actionBar }
        .onChange(of: viewModel.restImported) { _, count in
            guard let count, count > 0 else { return }
            toasts?.announce(
                String(localized: LocalizedStringResource(
                    "toast.clients.moreImported", defaultValue: "\(count) more clients imported"
                ).localized(in: locale)),
                haptic: true
            )
        }
    }

    // MARK: - Sections

    private var hero: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            if result.registered > 0 {
                SuccessSeal(size: 64).announcesScreen(LocalizedStringResource(
                    "import.result.title", defaultValue: "\(result.registered) new registrations"
                ))
            } else {
                Image(icon: .info)
                    .iconFont(28, weight: .medium)
                    .foregroundStyle(Palette.ink2)
                    .iconFrame(64)
                    .background(Palette.sunken, in: Circle())
                    .accessibilityHidden(true)
            }
            title
                .font(Typography.screenTitle)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("importClients.result.title")
            if result.registered > 0 {
                Text(spoken: LocalizedStringResource(
                    "import.result.subtitle",
                    defaultValue: """
                    Your \(term.pluralText(in: locale)) list is up to date. Add tags and notes whenever you like.
                    """
                ), locale: locale)
                    .font(Typography.body).foregroundStyle(Palette.ink2)
            }
        }
    }

    private var title: Text {
        if result.registered > 0 {
            Text(spoken: LocalizedStringResource(
                "import.result.title", defaultValue: "\(result.registered) new registrations"
            ), locale: locale)
        } else {
            Text("import.result.titleNone")
        }
    }

    /// The rows that were left out and why, one line each.
    private var details: some View {
        ListCard(dividerInset: 56) {
            if result.duplicates > 0 {
                detailRow(
                    icon: .repeatArrows,
                    text: LocalizedStringResource(
                        "import.result.duplicates", defaultValue: "\(result.duplicates) already in your list"
                    ),
                    detail: "import.result.duplicates.detail", identifier: "importClients.result.duplicates"
                )
            }
            if result.malformed > 0 {
                detailRow(
                    icon: .alert,
                    text: LocalizedStringResource(
                        "import.result.malformed", defaultValue: "\(result.malformed) entries skipped"
                    ),
                    detail: "import.result.malformed.detail", identifier: "importClients.result.malformed"
                )
            }
        }
    }

    private func detailRow(
        icon: Icon, text: LocalizedStringResource, detail: LocalizedStringKey, identifier: String
    ) -> some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            Image(icon: icon)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .iconFrame(32)
                .background(Palette.sunken, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(spoken: text, locale: locale).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(detail).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    /// What the free registrations did not cover, and the way to the plan that adds the rest.
    private var paywallOffer: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(spoken: LocalizedStringResource(
                    "import.result.blocked", defaultValue: "\(result.blocked) more need a plan"
                ), locale: locale)
                    .font(Typography.bodyStrong).foregroundStyle(Palette.sageText)
                Text("import.result.blocked.detail").font(Typography.meta).foregroundStyle(Palette.sageText)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("importClients.result.blocked")
            Text("import.result.blocked.notSaved").font(Typography.meta).foregroundStyle(Palette.sageText)
                .accessibilityIdentifier("importClients.result.notSaved")
            if let problem = viewModel.problem {
                InlineNotice(style: .warning, title: problem.title, message: problem.message)
                    .accessibilityIdentifier("importClients.problem")
            }
            if viewModel.canImportRest {
                Button { viewModel.importRestOfSelection() } label: {
                    Text(spoken: LocalizedStringResource(
                        "import.result.importRest", defaultValue: "Import the rest (\(result.blocked))"
                    ), locale: locale)
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("importClients.result.importRestButton")
            } else {
                Button { viewModel.showPaywall() } label: { Text("import.result.seePlans") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("importClients.result.seePlansButton")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.sageWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
    }

    private var actionBar: some View {
        Button(action: onViewClients) {
            Text(spoken: LocalizedStringResource(
                "import.result.viewClients", defaultValue: "View \(term.pluralText(in: locale))"
            ), locale: locale)
        }
        .buttonStyle(.belloPrimary)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("importClients.result.viewClientsButton")
        .motionBar()
    }
}
