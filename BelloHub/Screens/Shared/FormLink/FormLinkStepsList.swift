//
//  FormLinkStepsList.swift
//  BelloHub
//

import SwiftUI

/// The honest history of a link: what she did, what is still ahead and what came back. Read only.
struct FormLinkStepsList: View {
    let viewModel: FormSendViewModel
    let firstName: String

    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            ForEach(viewModel.steps) { step in
                HStack(spacing: Spacing.row) {
                    IconTile(icon: step.icon, tint: step.isAhead ? .neutral : .sage)
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(step.title).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        Text(detail(of: step)).font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("formLink.step.\(step.id)")
            }
        }
    }

    // MARK: - Words

    private func detail(of step: FormLinkStep) -> String {
        switch step.kind {
        case .notSent:
            return words("formLink.step.notSent.detail")
        case .waiting:
            return String(localized: LocalizedStringResource(
                "formLink.step.waiting.where", defaultValue: "It shows here and in \(firstName)'s record"
            ).localized(in: locale))
        case .waitingToEnd:
            return String(localized: LocalizedStringResource(
                "formLink.step.waitingToEnd.detail",
                defaultValue: "If \(firstName) answers first, the answer arrives as usual"
            ).localized(in: locale))
        case .shared(.copy):
            return viewModel.linkState == .copied ? words("formLink.step.copied.detail") : when(step)
        case .expired:
            return when(step) + " · " + words("formLink.step.expired.detail")
        case .ended:
            return when(step) + " · " + words("formLink.step.ended.detail")
        default:
            return when(step)
        }
    }

    private func when(_ step: FormLinkStep) -> String {
        guard let date = step.date else { return "" }
        return formatters.dayAndTime(
            date, now: viewModel.currentDate, today: words("formLink.today"), tomorrow: words("formLink.tomorrow")
        )
    }

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }

    private var formatters: Formatters {
        let timeZone = profile?.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile?.profile?.currencyCode ?? "USD")
    }
}
