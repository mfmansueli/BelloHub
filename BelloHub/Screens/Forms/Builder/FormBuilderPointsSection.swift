//
//  FormBuilderPointsSection.swift
//  BelloHub
//

import SwiftUI

/// "Result by points" (optional, off by default): the switch, then her indicators with their ranges and "+ Add
/// indicator". Only she sees values, indicators and results; the switch's line says so.
struct FormBuilderPointsSection: View {
    let viewModel: FormBuilderViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(title: "formBuilder.section.points") {
            ToggleRow(
                title: LocalizedStringResource("formBuilder.points.toggle").resolved(in: locale),
                subtitle: LocalizedStringResource("formBuilder.points.hint").resolved(in: locale),
                isOn: Binding(get: { viewModel.draft.scoresPoints }, set: { viewModel.setScoresPoints($0) }),
                identifier: "formBuilder.pointsToggle"
            )
            .belloCard()
            .disabled(viewModel.isReadOnly)
            if viewModel.draft.scoresPoints {
                ListCard {
                    ForEach(viewModel.draft.indicators) { indicator in
                        if viewModel.isReadOnly {
                            row(indicator)
                        } else {
                            Button { viewModel.edit(indicator) } label: { row(indicator) }
                                .buttonStyle(.belloRow)
                                .accessibilityIdentifier("formBuilder.indicator.\(indicator.id.uuidString)")
                        }
                    }
                    if viewModel.canAddIndicator, !viewModel.isReadOnly {
                        Button(action: viewModel.addIndicator) {
                            AddRowLabel(title: "formBuilder.addIndicator").padding(.horizontal, Spacing.md)
                        }
                        .buttonStyle(.belloRow)
                        .accessibilityIdentifier("formBuilder.addIndicator")
                    }
                }
            }
        }
    }

    private func row(_ indicator: FormIndicator) -> some View {
        ListRowContent(
            title: Text(verbatim: indicator.name), accessories: viewModel.isReadOnly ? [] : [.chevron]
        ) {
            IconTile(icon: .sliders, tint: .neutral)
        } details: {
            Text(verbatim: FormsWording.indicatorSummary(indicator, in: viewModel.draft, locale: locale))
            if let problem = viewModel.problem(ofIndicator: indicator.id) {
                Text(FormsWording.issue(problem, maxPoints: viewModel.maxPoints(for: indicator)))
                    .foregroundStyle(Palette.coralText)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
