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
        let steps = viewModel.steps
        let next = steps.first(where: \.isAhead)
        VStack(alignment: .leading, spacing: 0) {
            ForEach(steps) { step in
                TimelineRow(dot: step.mark(isNext: step == next).dot, isLast: step == steps.last) {
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(step.title).font(Typography.calloutStrong).foregroundStyle(Palette.ink)
                        Text(detail(of: step)).font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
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
            let place = LocalizedStringResource(
                "formLink.step.waiting.where", defaultValue: "The answer shows here and in \(firstName)'s record"
            ).resolved(in: locale)
            guard let expiresAt = viewModel.link?.expiresAt else { return place }
            let day = formatters.recentDate(expiresAt, now: viewModel.currentDate)
            return LocalizedStringResource("formLinks.until", defaultValue: "Works until \(day)")
                .resolved(in: locale) + " · " + place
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
        return formatters.recentMoment(date, now: viewModel.currentDate)
    }

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }

    private var formatters: Formatters {
        .forms(profile: profile, locale: locale)
    }
}
