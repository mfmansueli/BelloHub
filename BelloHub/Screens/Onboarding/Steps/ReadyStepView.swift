//
//  ReadyStepView.swift
//  BelloHub
//

import SwiftUI

/// 1.10 Onb-7-Ready (D115, MR-O3, ENTRY-01). "All set to start", one line saying the page goes online when she
/// chooses, and the readiness checklist Booking page shows
/// afterwards (`ReadinessChecklist`): her link (the first suggestion from her business name, checked live; Change
/// opens the link sheet; a returning professional keeps hers), where she sees clients, her services, the suggested
/// hours and the WhatsApp number. No import and no zero tiles (owner, D42: she would pass the free registrations before
/// knowing the app). "Go to Home" saves everything and opens the app.
struct ReadyStepView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var showsLinkSheet = false
    @Environment(\.locale) private var locale

    var body: some View {
        OnboardingStepLayout(
            title: Text("onb.ready.allSet"), subtitle: Text("onb.ready.line"), continueTitle: "onb.ready.go",
            isWorking: viewModel.isSaving, identifier: "ready", showsSeal: true, onContinue: viewModel.finish
        ) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                ReadinessChecklist(
                    readiness: viewModel.readyReadiness, values: values, identifierPrefix: "onboarding.ready",
                    opens: opens
                )
                .accessibilityIdentifier("onboarding.ready.checklist")
                // A failed finish shows once, as the toast with Try again (D125; `OnboardingViewModel.finishAsync`).
            }
            .announcesScreen("onb.ready.allSet")
        }
        .task(id: viewModel.readySlug) { await viewModel.checkReadyLinkAsync() }
        .belloSheet(isPresented: $showsLinkSheet) {
            ReadyLinkSheet(viewModel: viewModel)
        }
    }

    private var values: ReadinessChecklist.Values {
        let slug = viewModel.readySlug
        let formatters = Formatters(locale: locale, timeZone: .current, currencyCode: viewModel.draft.currencyCode)
        let hours = AvailabilityText(formatters: formatters, firstWeekday: Calendar.current.firstWeekday)
            .weekSummary(of: .starter(timeZoneID: viewModel.draft.timeZoneID, mode: viewModel.draft.workplaceMode))
        let whatsApp = viewModel.clientWhatsAppChoice.flatMap { $0.isEmpty ? nil : $0 }
            ?? (viewModel.draft.clientWhatsApp == nil ? viewModel.signInPhone : nil)
        return ReadinessChecklist.Values(
            name: ReadinessChecklist.shownName(
                displayName: viewModel.draft.displayName, businessName: viewModel.draft.businessName
            ),
            link: slug.isEmpty ? nil : BookingLink(slug: slug).display, linkCheck: viewModel.readyLinkCheck,
            setup: viewModel.readySetup, services: viewModel.readyServices, hours: hours,
            whatsApp: whatsApp.map(PhoneFormatter.shown)
        )
    }

    /// Each row goes back to the step that sets it; the link opens its sheet. The hours are a suggestion she checks
    /// later in Booking page, so that row opens nothing here.
    private func opens(_ item: BookingReadiness.Item) -> ReadinessChecklist.Opens? {
        switch item {
        case .name: .action { viewModel.goBack(to: .about) }
        case .link: viewModel.keepsReturningLink ? nil : .action { showsLinkSheet = true }
        case .place: .action { viewModel.goBack(to: .workplace) }
        case .services: .action { viewModel.goBack(to: .services) }
        case .whatsApp: .action { viewModel.goBack(to: .about) }
        case .hours: nil
        }
    }
}
