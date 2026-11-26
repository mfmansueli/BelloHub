//
//  SessionPlanFormFields.swift
//  BelloHub
//

import SwiftUI

/// The plan's own fields (4.8): the service, her name for it, how many sessions and how far apart, sessions done
/// before the plan, her notes and the rebook reminder. Every number is hers; the steppers only start somewhere.
struct SessionPlanFormFields: View {
    @Bindable var viewModel: SessionPlanViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            servicePicker
            BelloTextField(
                title: "sessionPlan.name", text: $viewModel.draft.name, prompt: "sessionPlan.name.prompt",
                errorMessage: nil, identifier: "sessionPlan.nameField"
            )
            steppers
            BelloNoteField(
                title: Text("sessionPlan.notes"), text: $viewModel.draft.notes, prompt: "sessionPlan.notes.prompt",
                isSensitive: true, identifier: "sessionPlan.notesField"
            )
            ToggleRow(
                title: LocalizedStringResource("sessionPlan.remind").resolved(in: locale),
                subtitle: LocalizedStringResource("sessionPlan.remind.detail").resolved(in: locale),
                isOn: $viewModel.draft.remindToRebook, identifier: "sessionPlan.remindToggle"
            )
            .belloCard(cornerRadius: Radius.tile)
        }
    }

    // MARK: - Service

    @ViewBuilder
    private var servicePicker: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("sessionPlan.service").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
            if viewModel.services.isEmpty {
                Text("sessionPlan.service.empty").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("sessionPlan.service.empty")
            } else {
                Picker(selection: serviceSelection) {
                    Text("sessionPlan.service.none").tag(UUID?.none)
                    ForEach(viewModel.services) { service in
                        Text(verbatim: service.name).tag(UUID?.some(service.id))
                    }
                } label: {
                    Text("sessionPlan.service")
                }
                .pickerStyle(.menu)
                .tint(Palette.ink)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .padding(.horizontal, Spacing.md)
                .belloCard(cornerRadius: Radius.tile)
                .accessibilityIdentifier("sessionPlan.servicePicker")
            }
        }
    }

    private var serviceSelection: Binding<UUID?> {
        Binding(get: { viewModel.draft.serviceID }, set: { viewModel.selectService($0) })
    }

    // MARK: - Numbers

    private var steppers: some View {
        let formatters = viewModel.business.formatters(displayLocale: locale)
        let draft = viewModel.draft
        return VStack(spacing: 0) {
            Stepper(value: totalBinding, in: SessionPlanRules.sessionRange) {
                labeled("sessionPlan.sessions", value: formatters.number(draft.totalSessions))
            }
            .frame(minHeight: Spacing.touchTarget)
            .accessibilityIdentifier("sessionPlan.sessionsStepper")
            divider
            Stepper(value: intervalBinding, in: SessionPlanRules.intervalWeekRange) {
                labeled("sessionPlan.interval", value: formatters.weeks(draft.intervalWeeks))
            }
            .frame(minHeight: Spacing.touchTarget)
            .accessibilityIdentifier("sessionPlan.intervalStepper")
            divider
            Stepper(
                value: $viewModel.draft.sessionsBefore,
                in: SessionPlanRules.beforeRange(totalSessions: draft.totalSessions)
            ) {
                labeled("sessionPlan.before", value: formatters.number(draft.sessionsBefore))
            }
            .frame(minHeight: Spacing.touchTarget)
            .accessibilityIdentifier("sessionPlan.beforeStepper")
            Text("sessionPlan.before.detail").font(Typography.meta).foregroundStyle(Palette.ink2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.md)
        .belloCard(cornerRadius: Radius.tile)
    }

    private var totalBinding: Binding<Int> {
        Binding(get: { viewModel.draft.totalSessions }, set: { viewModel.setTotalSessions($0) })
    }

    private var intervalBinding: Binding<Int> {
        Binding(get: { viewModel.draft.intervalWeeks }, set: { viewModel.setIntervalWeeks($0) })
    }

    private var divider: some View {
        Rectangle().fill(Palette.hairline).frame(height: 1).padding(.vertical, Spacing.sm).accessibilityHidden(true)
    }

    private func labeled(_ title: LocalizedStringKey, value: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(title).font(Typography.meta).foregroundStyle(Palette.ink2)
            Text(verbatim: value).font(Typography.bodyStrong).foregroundStyle(Palette.ink).motionNumber(value)
        }
    }
}
