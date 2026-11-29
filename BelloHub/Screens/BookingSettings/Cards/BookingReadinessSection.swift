//
//  BookingReadinessSection.swift
//  BelloHub
//

import SwiftUI

/// "Before going online": what her booking page needs to go online (the rule is `PublishPayloads.firstPublishBlocker`),
/// as the shared `ReadinessChecklist` the setup's Ready step shows (D115). Only what blocks reads as required (owner,
/// 2026-11-28: "Requirements to go online" made the place and the hours look like blockers):
/// 1. Her link, "Required" until chosen
/// 2. Where she sees clients: the address of her place, the area she covers, or both, "Optional" (D-D)
/// 3. At least one active service, "Required" until there is one
/// 4. Her hours, never blocking, "Check" while they are still the suggested starter week (BS-18)
/// Only displayed when her page is not yet online. Every row opens the screen that fixes it (SET-03): the services and
/// hours rows push their `MoreRoute` on the More stack.
struct BookingReadinessSection: View {
    let viewModel: BookingSettingsViewModel
    let publishing: PublishingService
    /// "Tue to Sat · 09:00 – 19:00", formatted by the screen in her business time zone.
    let hoursSummary: String
    let onOpenShareLink: () -> Void
    let onOpenWorkplace: () -> Void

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

    @ViewBuilder
    private var guidanceNotice: some View {
        if !viewModel.isReadyToGoOnline {
            InlineNotice(
                style: .warning,
                title: "bookingSettings.requirements.pendingTitle"
            )
            .accessibilityIdentifier("bookingSettings.requirements.pendingNotice")
        } else {
            InlineNotice(
                style: .info,
                title: "bookingSettings.requirements.readyTitle"
            )
            .accessibilityIdentifier("bookingSettings.requirements.readyNotice")
        }
        if viewModel.leavesServicesOut {
            InlineNotice(
                style: .info,
                title: Text(spoken: LocalizedStringResource(
                    "bookingSettings.servicesLimit",
                    defaultValue: "Your page shows \(PublishPayloads.servicesLimit) services at most"
                ), locale: locale),
                message: Text("bookingSettings.servicesLimit.message")
            )
            .accessibilityIdentifier("bookingSettings.servicesLimitNotice")
        }
    }
}
