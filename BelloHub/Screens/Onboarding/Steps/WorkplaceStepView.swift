//
//  WorkplaceStepView.swift
//  BelloHub
//

import SwiftUI

/// "Where do you see clients?" (D115): her country first (the same row as Language and region: it sets the currency,
/// the page languages and where the address search looks), then her business time zone from that country's list
/// (D215: chosen here, never read from the iPhone's region; the same row as Language and region), then her place,
/// home visits or both; her place's address from the search, and the area she covers for home visits. Everything is
/// optional and Continue always works: Booking page has the same choices later.
struct WorkplaceStepView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var showsAddressSearch = false
    @Environment(\.motionPolicy) private var policy

    var body: some View {
        OnboardingStepLayout(
            title: Text("onb.workplace.title"), subtitle: Text("onb.workplace.subtitle"),
            identifier: "workplace", onContinue: viewModel.goNext
        ) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                RegionChoiceRow(
                    title: LocalizedStringResource("onb.workplace.country"),
                    presets: viewModel.regions.presetsForPicker, selectedCode: viewModel.draft.regionCode,
                    identifier: "onboarding.workplace.countryRow", listPrefix: "onboarding.workplace.country",
                    onChoose: viewModel.setRegion
                )
                TimeZoneChoiceRow(
                    options: viewModel.timeZoneOptions,
                    selection: Binding(get: { viewModel.draft.timeZoneID }, set: viewModel.setTimeZone),
                    identifier: "onboarding.workplace.timeZoneMenu", listPrefix: "onboarding.workplace.timeZone"
                )
                WorkplaceModeCards(
                    selection: viewModel.workplaceMode, identifierPrefix: "onboarding.workplace",
                    onChoose: viewModel.setWorkplaceMode
                )
                if viewModel.workplaceMode.hasPlace {
                    WorkplaceAddressRow(
                        location: viewModel.draft.location, identifierPrefix: "onboarding.workplace"
                    ) { showsAddressSearch = true }
                    .transition(.opacity)
                }
                if viewModel.workplaceMode.visitsHomes {
                    ServiceAreaField(text: areaBinding, identifier: "onboarding.workplace.areaField")
                        .transition(.opacity)
                }
            }
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: viewModel.workplaceMode)
        }
        .belloSheet(isPresented: $showsAddressSearch) {
            AddressSearchSheet(regionCode: viewModel.draft.regionCode) { viewModel.setLocation($0) }
        }
    }

    private var areaBinding: Binding<String> {
        Binding(get: { viewModel.draft.serviceArea ?? "" }, set: viewModel.setServiceArea)
    }
}
