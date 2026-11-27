//
//  BookingReadinessSection.swift
//  BelloHub
//

import SwiftUI

/// Shows the professional what her booking page needs to go online (the rule is
/// `PublishPayloads.firstPublishBlocker`):
/// 1. Her link address (slug), required
/// 2. Her store/workplace location address, optional (D-D: home-visit professionals have none to publish)
/// 3. At least one active service, required
/// 4. Her hours, never blocking, but flagged while they are still the suggested starter week (BS-18)
/// Only displayed when her page is not yet online, giving her a clear checklist of what is missing. Every row opens the
/// screen that fixes it (SET-03): the services and hours rows push their `MoreRoute` on the More stack.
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
                    ListCard(dividerInset: 56) {
                        linkRow
                        workplaceRow
                        servicesRow
                        hoursRow
                    }
                    guidanceNotice
                }
            }
            // Contain: without it the section's identifier would replace every row's own.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("bookingSettings.requirementsSection")
        }
    }

    private var linkRow: some View {
        Button(action: onOpenShareLink) {
            HStack(spacing: Spacing.row) {
                Image(icon: viewModel.hasConfiguredLink ? .check : .link)
                    .foregroundStyle(viewModel.hasConfiguredLink ? Palette.sageText : Palette.roseText)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text("bookingSettings.requirements.link")
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                    if let link = viewModel.link {
                        Text(verbatim: link.display)
                            .font(Typography.meta)
                            .foregroundStyle(Palette.ink2)
                    } else {
                        Text("bookingSettings.requirements.linkMissing")
                            .font(Typography.meta)
                            .foregroundStyle(Palette.roseText)
                    }
                }
                Spacer()
                Image(icon: .forward)
                    .foregroundStyle(Palette.ink3)
            }
            .padding(.vertical, Spacing.xs)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("bookingSettings.requirements.linkRow")
    }

    private var workplaceRow: some View {
        Button(action: onOpenWorkplace) {
            HStack(spacing: Spacing.row) {
                Image(icon: viewModel.hasCompleteWorkplace ? .check : .mapPin)
                    .foregroundStyle(viewModel.hasCompleteWorkplace ? Palette.sageText : Palette.ink2)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text("bookingSettings.requirements.workplace")
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                    if let summary = viewModel.locationSummary {
                        Text(verbatim: summary)
                            .font(Typography.meta)
                            .foregroundStyle(Palette.ink2)
                    } else {
                        Text("bookingSettings.requirements.workplaceOptional")
                            .font(Typography.meta)
                            .foregroundStyle(Palette.ink2)
                    }
                }
                Spacer()
                Image(icon: .forward)
                    .foregroundStyle(Palette.ink3)
            }
            .padding(.vertical, Spacing.xs)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("bookingSettings.requirements.workplaceRow")
    }

    private var servicesRow: some View {
        NavigationLink(value: MoreRoute.services) {
            HStack(spacing: Spacing.row) {
                Image(icon: viewModel.hasActiveServices ? .check : .scissors)
                    .foregroundStyle(viewModel.hasActiveServices ? Palette.sageText : Palette.roseText)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text("bookingSettings.requirements.services")
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                    if viewModel.hasActiveServices {
                        Text(servicesActiveText)
                            .font(Typography.meta)
                            .foregroundStyle(Palette.ink2)
                    } else {
                        Text("bookingSettings.requirements.servicesMissing")
                            .font(Typography.meta)
                            .foregroundStyle(Palette.roseText)
                    }
                }
                Spacer()
                Image(icon: .forward)
                    .foregroundStyle(Palette.ink3)
            }
            .padding(.vertical, Spacing.xs)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("bookingSettings.requirements.servicesRow")
    }

    /// Her week as clients will see it. The starter week (Mon to Fri, 09 to 18) is a guess, so it asks to be checked.
    private var hoursRow: some View {
        NavigationLink(value: MoreRoute.availability) {
            HStack(spacing: Spacing.row) {
                Image(icon: viewModel.hoursAreStarter ? .clock : .check)
                    .foregroundStyle(viewModel.hoursAreStarter ? Palette.ink2 : Palette.sageText)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text("bookingSettings.requirements.hours")
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                    Text(spoken: hoursSummary, locale: locale)
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                    if viewModel.hoursAreStarter {
                        Text("bookingSettings.requirements.hoursStarter")
                            .font(Typography.meta)
                            .foregroundStyle(Palette.ink2)
                    }
                }
                Spacer()
                Image(icon: .forward)
                    .foregroundStyle(Palette.ink3)
            }
            .padding(.vertical, Spacing.xs)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("bookingSettings.requirements.hoursRow")
    }

    private var servicesActiveText: LocalizedStringKey {
        "bookingSettings.requirements.servicesActive"
    }

    @ViewBuilder
    private var guidanceNotice: some View {
        if !viewModel.isReadyToGoOnline {
            InlineNotice(
                style: .warning,
                title: "bookingSettings.requirements.pendingTitle",
                message: "bookingSettings.requirements.pendingMessage"
            )
            .accessibilityIdentifier("bookingSettings.requirements.pendingNotice")
        } else {
            InlineNotice(
                style: .info,
                title: "bookingSettings.requirements.readyTitle",
                message: "bookingSettings.requirements.readyMessage"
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
