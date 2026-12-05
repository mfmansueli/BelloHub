//
//  SavedRecap.swift
//  BelloHub
//

import SwiftUI

/// What she wrote, folded under the steps of the Saved step (D163, S1): one touch opens it. Nothing to open, nothing
/// shown.
struct SavedRecap: View {
    let viewModel: TreatmentFlowViewModel

    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @Environment(\.controlSize) private var controlSize
    @State private var isOpen = false

    var body: some View {
        let rows = rows
        if !rows.isEmpty {
            DisclosureGroup(isExpanded: $isOpen) {
                list(rows).padding(.top, Spacing.sm)
            } label: {
                Text("visitForm.saved.summary").font(Typography.emphasis).foregroundStyle(Palette.ink)
                    .frame(minHeight: Spacing.target(for: controlSize), alignment: .leading)
                    .accessibilityIdentifier("treatmentFlow.saved.summaryToggle")
            }
            .tint(Palette.ink2)
            .animation(MotionChange.animation(.rows, policy: policy), value: isOpen)
        }
    }

    private func list(_ rows: [VisitRecap.Row]) -> some View {
        ListCard(dividerInset: Spacing.md) {
            ForEach(rows) { row in
                LabelOverValueRow(label: Text(verbatim: row.label)) { Text(verbatim: row.value) }
                    .accessibilityIdentifier("treatmentFlow.saved.summary.\(row.id)")
            }
        }
        .environment(\.isOnMist, false)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("treatmentFlow.saved.summary")
    }

    private var rows: [VisitRecap.Row] {
        let locale = locale
        let yes = LocalizedStringResource("health.answer.yes", defaultValue: "Yes").resolved(in: locale)
        let no = LocalizedStringResource("health.answer.no", defaultValue: "No").resolved(in: locale)
        let formatters = viewModel.formatters
        return VisitRecap.rows(
            draft: viewModel.draft, fields: viewModel.fields, photoCount: viewModel.photos.count,
            words: VisitRecap.Words(
                howItWent: LocalizedStringResource("treatmentFlow.result.title").resolved(in: locale),
                photos: LocalizedStringResource("visitForm.photos").resolved(in: locale),
                result: { $0.title.resolved(in: locale) },
                answer: { value, field in
                    TreatmentAnswerFormat.display(value, input: field.input, yes: yes, no: no, locale: locale)
                },
                count: { formatters.number($0) }
            )
        )
    }
}
