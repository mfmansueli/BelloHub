//
//  HomeNextVisitSection.swift
//  BelloHub
//

import SwiftUI

/// The next visit on Home with what to read before it. The summary is read here, so only the visit on screen is.
struct HomeNextVisitSection: View {
    let viewModel: HomeViewModel
    let digest: AgendaDigest
    let visit: AgendaDigest.Visit
    let formatters: Formatters
    let onRunningLate: () -> Void
    @Environment(ProfileService.self) private var profile
    @Environment(\.locale) private var locale

    var body: some View {
        HomeNextVisitCard(
            digest: digest, visit: visit, formatters: formatters, onRunningLate: onRunningLate,
            // Late is for today only (JOURNEY-05): the next visit can be days away.
            showsRunningLate: digest.nextIsToday && visit.appointment.status.holdsTime,
            summary: viewModel.summary(
                for: visit, template: profile.template, professions: profile.profile?.professions ?? [],
                formatters: formatters, locale: locale
            )
        )
        // Read again when the next visit, its client or what was written changes.
        .task(id: HomeSummaryKey(visit: visit, marks: viewModel.recordMarks)) {
            await viewModel.loadSummary(for: visit, now: Date(), list: formatters.list)
        }
    }
}
