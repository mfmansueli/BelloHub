//
//  BookingReadinessSection.swift
//  BelloHub
//

import SwiftUI

/// "On your page" (MR-BB3, D286): what her booking page needs to go online (the rule is `GoOnlineMinimums`, D215), as
/// the shared `ReadinessChecklist` the setup's Ready step shows (D115), followed by the parts that are hers to add
/// (`extras`: photo, training, WhatsApp, more ways to share). Each row says Required while it is missing (the
/// services row carries "No price" when its services only wait for values, D256), and opens the screen that fixes it
/// (SET-03): the services row opens Set prices while values are missing, Services otherwise. A Go online with
/// something missing lights the missing rows here and shows one warning line above the list (D261). On a page already
/// online (never taken offline by the rule) the list gives way to one line with the real reason and "See what's
/// missing", which opens the first item still missing.
struct BookingReadinessSection<Extras: View>: View {
    let viewModel: BookingSettingsViewModel
    let publishing: PublishingService
    /// "Tue to Sat · 09:00 – 19:00", formatted by the screen in her business time zone.
    let hoursSummary: String
    let focus: AccessibilityFocusState<BookingReadiness.Item?>.Binding
    let onOpenShareLink: () -> Void
    let onOpenWorkplace: () -> Void
    let onOpenSetPrices: () -> Void
    /// Opens what a page already online still misses.
    let onOpenMissing: (GoOnlineMinimums.Item) -> Void
    @ViewBuilder let extras: () -> Extras

    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(title: "bookingSettings.group.onPage") {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if publishing.state.isLive, let first = viewModel.missingMinimums.first {
                    ActionLine(
                        text: Text(first.liveReason(
                            mode: viewModel.setup.workplaceMode, servicesGap: viewModel.servicesGap
                        ).localized(in: locale)),
                        tone: .attention, actionTitle: Text("goOnline.seeMissing"),
                        identifier: "bookingSettings.liveMissing"
                    ) { onOpenMissing(first) }
                }
                if let count = viewModel.missingLineCount { missingLine(count) }
                checklist
                guidanceNotice
                extras()
            }
        }
        // Contain: without it the section's identifier would replace every row's own.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("bookingSettings.requirementsSection")
        .id(BookingReadinessScroll.id)
    }

    /// "1 item missing to go online", in the warning tone, where she is looking (no toast, D125). VoiceOver hears it
    /// as an announcement when it appears (`BookingSettingsContentView+GoOnline`).
    private func missingLine(_ count: Int) -> some View {
        StatusLine(
            text: Text(BookingReadinessScroll.missingLine(count).localized(in: locale)), icon: .attention,
            tone: .warning
        )
            .accessibilityIdentifier("bookingSettings.requirements.missingLine")
    }

    private var checklist: some View {
        ReadinessChecklist(
            readiness: viewModel.readiness,
            values: ReadinessChecklist.Values(
                name: ReadinessChecklist.shownName(
                    displayName: viewModel.displayName, businessName: viewModel.businessName
                ),
                business: viewModel.businessName, saysWhereNameLives: true,
                link: viewModel.link?.display, linkCheck: viewModel.hasConfiguredLink ? .available : .unknown,
                setup: viewModel.setup, services: viewModel.servicesReadiness, hours: hoursSummary
            ),
            identifierPrefix: "bookingSettings.requirements",
            lit: viewModel.litRows,
            focus: focus
        ) { item in
            switch item {
            case .name: .route(.account)
            case .link: .action(onOpenShareLink)
            case .place: .action(onOpenWorkplace)
            case .services where viewModel.servicesRowOpensSetPrices: .action(onOpenSetPrices)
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
