//
//  ProfessionStepView.swift
//  BelloHub
//

import SwiftUI

/// 1.3 Onb-2-Profession. She can choose more than one; the choice shapes the suggested services, tags and record
/// fields on the next steps. The cards are the shared profession grid (D115, also Account, Profession): an icon tile
/// per profession, two columns while every word fits; the thirteen (D181) scroll above Continue when they do not fit.
struct ProfessionStepView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        OnboardingStepLayout(
            title: Text("onb.profession.title"), subtitle: Text("onb.profession.subtitle"),
            canContinue: viewModel.canContinue, identifier: "profession", onContinue: viewModel.goNext
        ) {
            ProfessionChoiceGrid(
                entries: viewModel.availableProfessions, isSelected: viewModel.isSelected,
                identifierPrefix: "onboarding.profession", onToggle: viewModel.toggle
            )
        }
    }
}
