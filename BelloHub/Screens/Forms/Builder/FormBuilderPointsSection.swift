//
//  FormBuilderPointsSection.swift
//  BelloHub
//

import SwiftUI

/// The result by points (optional, off by default): the switch, then one card that opens it, with Edit and the ranges
/// on a band (D163, F5; each indicator's own card when there are several). Switching it off and "Add indicator" are in
/// the indicator's sheet. Only she sees values, indicators and results; the switch's line says so.
struct FormBuilderPointsSection: View {
    let viewModel: FormBuilderViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        if viewModel.draft.scoresPoints {
            VStack(spacing: Spacing.row) {
                ForEach(viewModel.draft.indicators) { indicator in
                    ListCard {
                        if viewModel.isReadOnly {
                            row(indicator)
                        } else {
                            Button { viewModel.edit(indicator) } label: { row(indicator) }
                                .buttonStyle(.belloRow)
                                .accessibilityIdentifier("formBuilder.indicator.\(indicator.id.uuidString)")
                        }
                    }
                }
            }
            .environment(\.isOnMist, false)
        } else {
            ToggleRow(
                title: LocalizedStringResource("formBuilder.points.toggle").resolved(in: locale),
                subtitle: LocalizedStringResource("formBuilder.points.hint").resolved(in: locale),
                isOn: Binding(get: { false }, set: { viewModel.setScoresPoints($0) }),
                identifier: "formBuilder.pointsToggle"
            )
            .belloCard()
            .environment(\.isOnMist, false)
            .disabled(viewModel.isReadOnly)
        }
    }

    /// One indicator is "Add up points"; with several each card says which.
    private func title(_ indicator: FormIndicator) -> String {
        viewModel.draft.indicators.count > 1
            ? indicator.name : LocalizedStringResource("formBuilder.points.toggle").resolved(in: locale)
    }

    private func row(_ indicator: FormIndicator) -> some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            RowWithEnd(title: title(indicator)) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(verbatim: title(indicator)).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text(verbatim: FormsWording.indicatorSummary(indicator, in: viewModel.draft, locale: locale))
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .fixedSize(horizontal: false, vertical: true)
            } end: {
                if !viewModel.isReadOnly {
                    Text("forms.action.edit").font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                }
            }
            if !indicator.ranges.isEmpty { RangeBand(segments: segments(indicator)) }
            problem(indicator)
                .font(Typography.meta)
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.leading)
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func problem(_ indicator: FormIndicator) -> some View {
        if let problem = viewModel.problem(ofIndicator: indicator.id) {
            Text(FormsWording.issue(problem, maxPoints: viewModel.maxPoints(for: indicator)))
                .foregroundStyle(Palette.coralText)
        } else if let caution = viewModel.caution(aboutIndicator: indicator.id) {
            Text(FormsWording.caution(caution)).foregroundStyle(Palette.amberText)
        }
    }

    private func segments(_ indicator: FormIndicator) -> [RangeBand.Segment] {
        let ranges = FormScoring.sortedRanges(indicator.ranges)
        return ranges.enumerated().map { index, range in
            RangeBand.Segment(
                name: FormsWording.rangeName(range, at: index, locale: locale),
                span: FormsWording.rangeBounds(at: index, in: ranges)?.resolved(in: locale) ?? ""
            )
        }
    }
}
