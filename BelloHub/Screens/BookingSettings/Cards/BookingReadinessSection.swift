//
//  BookingReadinessSection.swift
//  BelloHub
//

import SwiftUI

/// "Before going online": what her booking page needs to go online (the rule is `GoOnlineMinimums`, D215), as the
/// shared `ReadinessChecklist` the setup's Ready step shows (D115). Each row says Required while it is missing:
/// 1. Her link
/// 2. Where she sees clients: the address of her place (alone or with home visits), the area for home visits only
/// 3. A switched-on service with its time and a price (or "price on request")
/// 4. Her hours: required without a bookable day, "Check" while they are still the suggested starter week (BS-18)
/// Every row opens the screen that fixes it (SET-03): the services and hours rows push their `MoreRoute` on the More
/// stack. On a page already online (never taken offline by the rule) the list gives way to one line that opens the
/// first item still missing.
struct BookingReadinessSection: View {
    let viewModel: BookingSettingsViewModel
    let publishing: PublishingService
    /// "Tue to Sat · 09:00 – 19:00", formatted by the screen in her business time zone.
    let hoursSummary: String
    let onOpenShareLink: () -> Void
    let onOpenWorkplace: () -> Void
    /// Opens what a page already online still misses (the same routing as Go online).
    let onOpenMissing: (GoOnlineMinimums.Item) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        if !publishing.state.isLive {
            SettingsSection(title: "bookingSettings.requirements.title") {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    checklist
                    guidanceNotice
                }
            }
            // Contain: without it the section's identifier would replace every row's own.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("bookingSettings.requirementsSection")
        } else if let first = viewModel.missingMinimums.first {
            ActionLine(
                text: Text(spoken: LocalizedStringResource(
                    "bookingSettings.completePage",
                    defaultValue: "Complete your page: \(String(interface: first.addLabel))"
                ), locale: locale),
                tone: .attention, actionTitle: Text("bookingSettings.completePage.action"),
                identifier: "bookingSettings.completePage"
            ) { onOpenMissing(first) }
        }
    }

    private var checklist: some View {
        ReadinessChecklist(
            readiness: viewModel.readiness,
            values: ReadinessChecklist.Values(
                link: viewModel.link?.display, linkCheck: viewModel.hasConfiguredLink ? .available : .unknown,
                setup: viewModel.setup, serviceCount: viewModel.activeServiceCount, hours: hoursSummary
            ),
            identifierPrefix: "bookingSettings.requirements"
        ) { item in
            switch item {
            case .link: .action(onOpenShareLink)
            case .place: .action(onOpenWorkplace)
            case .services: .route(.services)
            case .hours: .route(.availability)
            case .whatsApp: nil
            }
        }
    }

    /// Status lines only (D125): while something is missing the section title and the unchecked rows already say so,
    /// so "Add the required items to go online" was removed; "Ready" and the services limit only inform.
    @ViewBuilder
    private var guidanceNotice: some View {
        if viewModel.isReadyToGoOnline {
            StatusLine(text: Text("bookingSettings.requirements.readyTitle"), icon: .check)
                .accessibilityIdentifier("bookingSettings.requirements.readyNotice")
        }
        if viewModel.leavesServicesOut {
            StatusLine(
                title: Text(spoken: LocalizedStringResource(
                    "bookingSettings.servicesLimit",
                    defaultValue: "Your page shows \(PublishPayloads.servicesLimit) services at most"
                ), locale: locale),
                text: Text("bookingSettings.servicesLimit.message"),
                icon: .info
            )
            .accessibilityIdentifier("bookingSettings.servicesLimitNotice")
        }
    }
}
