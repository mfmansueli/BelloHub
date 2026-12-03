//
//  FormBuilderPointsSection.swift
//  BelloHub
//

import SwiftUI

/// The result by points (optional, off by default): the switch, then one row that opens it, with the total and the
/// ranges (each indicator's own row when there are several). Switching it off and "Add indicator" are in the
/// indicator's sheet. Only she sees values, indicators and results; the switch's line says so.
struct FormBuilderPointsSection: View {
    let viewModel: FormBuilderViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        if viewModel.draft.scoresPoints {
            ListCard(dividerInset: Spacing.md) {
                ForEach(viewModel.draft.indicators) { indicator in
                    if viewModel.isReadOnly {
                        row(indicator)
                    } else {
                        Button { viewModel.edit(indicator) } label: { row(indicator) }
                            .buttonStyle(.belloRow)
                            .accessibilityIdentifier("formBuilder.indicator.\(indicator.id.uuidString)")
                    }
                }
            }
        } else {
            ToggleRow(
                title: LocalizedStringResource("formBuilder.points.toggle").resolved(in: locale),
                subtitle: LocalizedStringResource("formBuilder.points.hint").resolved(in: locale),
                isOn: Binding(get: { false }, set: { viewModel.setScoresPoints($0) }),
                identifier: "formBuilder.pointsToggle"
            )
            .belloCard()
            .disabled(viewModel.isReadOnly)
        }
    }

    /// One indicator is "Add up points"; with several each row says which.
    private func title(_ indicator: FormIndicator) -> Text {
        viewModel.draft.indicators.count > 1
            ? Text(verbatim: indicator.name) : Text("formBuilder.points.toggle")
    }

    private func row(_ indicator: FormIndicator) -> some View {
        ListRowContent(
            title: title(indicator), accessories: viewModel.isReadOnly ? [] : [.chevron]
        ) {
            IconTile(icon: .list, tint: .neutral)
        } details: {
            Text(verbatim: FormsWording.indicatorSummary(indicator, in: viewModel.draft, locale: locale))
            if let problem = viewModel.problem(ofIndicator: indicator.id) {
                Text(FormsWording.issue(problem, maxPoints: viewModel.maxPoints(for: indicator)))
                    .foregroundStyle(Palette.coralText)
            } else if let caution = viewModel.caution(aboutIndicator: indicator.id) {
                Text(FormsWording.caution(caution)).foregroundStyle(Palette.amberText)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
