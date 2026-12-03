//
//  ClientProfileView+BeforeVisit.swift
//  BelloHub
//

import SwiftUI

extension ClientProfileView {
    /// The summary on top (14A): what is important and the last time. What to remember is in About, one tap away.
    @ViewBuilder
    func beforeVisit(_ client: Client, now: Date) -> some View {
        let summary = BeforeVisitSummary(
            client: client,
            important: ImportantToKnow(
                client, template: profile.template, professions: profile.profile?.professions ?? [],
                formatters: formatters, locale: locale
            ),
            visits: viewModel.visitsSoFar, remembersToday: false
        )
        if !summary.important.isEmpty || !summary.isFirstTime {
            BeforeVisitCard(
                summary: summary, firstName: client.firstName, formatters: formatters, now: now, showsRemember: false,
                showsFirstTime: false, identifier: "clientProfile.summary",
                onOpenAbout: { viewModel.section = .info }, onOpenLast: openLast
            )
        }
    }

    private func openLast(_ last: BeforeVisitSummary.LastTime) {
        switch last {
        case .written(let visit): openVisit(visit)
        case .unwritten(let booking): onVisitFlow(viewModel.pendingRecordRequest(for: booking))
        }
    }
}
