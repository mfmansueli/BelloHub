//
//  ProfessionStepView.swift
//  BelloHub
//

import SwiftUI

/// 1.3 Onb-2-Profession. She can choose more than one; the choice shapes the suggested services, tags and record
/// fields on the next steps. The cards are the shared profession grid (D115, also Account, Profession): an icon tile
/// per profession, two columns while every word fits; the thirteen (D181) scroll above Continue when they do not fit.
/// Under the grid, for injectors and foot care, the word for the people she sees comes already set to "Patients"
/// (forms plan 12.5), with the system menu to change it; she can change it later in Language and region too.
struct ProfessionStepView: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        OnboardingStepLayout(
            title: Text("onb.profession.title"), subtitle: Text("onb.profession.subtitle"),
            canContinue: viewModel.canContinue, identifier: "profession", onContinue: viewModel.goNext
        ) {
            ProfessionChoiceGrid(
                entries: viewModel.availableProfessions, isSelected: viewModel.isSelected,
                identifierPrefix: "onboarding.profession", onToggle: viewModel.toggle
            )
            if viewModel.showsClientTerm { clientTermSection }
        }
    }

    // MARK: - Client term

    private var clientTermSection: some View {
        SettingsSection(title: "onb.clientTerm.title") {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ListCard {
                    // The shared menu row (ROW-1): the section title says what the row is, so it shows only the word.
                    MenuRow(
                        title: "onb.clientTerm.title", selection: clientTermBinding,
                        value: viewModel.draft.clientTerm.titlePlural(in: locale), showsTitle: false
                    ) {
                        ForEach(ClientTerm.allCases) { term in
                            Text(verbatim: term.titlePlural(in: locale)).tag(term)
                        }
                    }
                    .accessibilityIdentifier("onboarding.profession.clientTermMenu")
                    .padding(.horizontal, Spacing.md)
                }
                clientTermNote
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("onboarding.profession.clientTermNote")
            }
        }
        .accessibilityIdentifier("onboarding.profession.clientTerm")
    }

    /// Says where the word came from while it is the suggested one, and always where she changes it later.
    private var clientTermNote: Text {
        guard let suggestion = viewModel.clientTermSuggestion, suggestion.term == viewModel.draft.clientTerm,
              let plural = viewModel.catalog.professions.entry(for: suggestion.profession)?.plural else {
            return Text("onb.clientTerm.later")
        }
        return Text(LocalizedStringResource(
            "onb.clientTerm.suggested",
            defaultValue: "Suggested for \(plural). You can change it later in More, Language and region."
        ))
    }

    private var clientTermBinding: Binding<ClientTerm> {
        Binding(get: { viewModel.draft.clientTerm }, set: { viewModel.setClientTerm($0) })
    }
}
