//
//  VisitFormSheetContent.swift
//  BelloHub
//

import SwiftUI

/// The sheets of the visit form: the service with its day and booking, the plan, which parts of the last visit to
/// repeat, and everything about the client.
struct VisitFormSheetContent: View {
    let sheet: VisitFormSheet
    let viewModel: TreatmentFlowViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        switch sheet {
        case .service: VisitServiceSheet(viewModel: viewModel)
        case .plan: VisitPlanSheet(viewModel: viewModel)
        case .reuse: reuse
        case .about: about
        case .whatToRecord: whatToRecord
        }
    }

    @ViewBuilder
    private var reuse: some View {
        if let source = viewModel.reuseSource {
            let day = viewModel.formatters.dayMonth(source.performedAt ?? source.createdAt)
            ReuseVisitSheet(
                record: source, startTitle: "reuseVisit.use",
                intro: Text(spoken: LocalizedStringResource(
                    "reuseVisit.intro.fillsEmpty",
                    defaultValue: "Only empty fields are filled, from \(day)."
                ), locale: locale)
            ) { parts in
                viewModel.repeatParts(parts)
                dismiss()
            }
        }
    }

    /// The form follows at once: the visit reads the same template.
    private var whatToRecord: some View {
        NavigationStack {
            RecordTemplateView(profile: viewModel.profile, tab: .visit)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("visitForm.whatToRecord.closeButton")
                    }
                }
        }
    }

    @ViewBuilder
    private var about: some View {
        if let client = viewModel.client, let summary = viewModel.summary {
            AboutClientSheet(
                client: client, summary: summary, fields: viewModel.answeredClientFields,
                formatters: viewModel.formatters, now: viewModel.now()
            )
        }
    }
}
