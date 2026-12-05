//
//  SessionPlanFormFields.swift
//  BelloHub
//

import SwiftUI

/// The plan's own fields (4.8): the service, her name for it, how many sessions and how far apart, sessions done
/// before the plan, her notes and the rebook reminder. Every number is hers; the steppers only start somewhere.
struct SessionPlanFormFields: View {
    @Bindable var viewModel: SessionPlanViewModel
    /// "New service" on the pushed list (D108).
    @State private var addsService = false
    /// Edit or Delete asked on a row of the service list (PICK-2).
    @State private var serviceRequest: CatalogChoiceRequest?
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

    /// D108: one row that pushes her services ("No service" and "New service" on the list); with none yet, the list
    /// is where she adds the first.
    private var servicePicker: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if viewModel.services.isEmpty {
                Text("sessionPlan.service.empty").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("sessionPlan.service.empty")
            }
            ChoiceLink(
                title: LocalizedStringResource("sessionPlan.service"),
                value: viewModel.selectedService?.name ?? LocalizedStringResource("sessionPlan.service.none")
                    .resolved(in: locale),
                identifier: "sessionPlan.servicePicker"
            ) { serviceList }
            .belloCard(cornerRadius: Radius.tile)
        }
        .belloSheet(isPresented: $addsService) { NewServiceSheet { viewModel.serviceWasCreated($0) } }
    }

    private var serviceList: some View {
        ChoiceListView(
            title: LocalizedStringResource("newAppointment.serviceList.title", defaultValue: "Choose service"),
            // Her packages too (D184): choosing one fills in its sessions and interval.
            options: viewModel.services.map { service in
                ChoiceOption(
                    id: service.id, title: PackageRules.title(of: service, among: viewModel.services),
                    subtitle: service.package.map { terms in
                        LocalizedStringResource(
                            "sessionPlan.service.package", defaultValue: "Package · \(terms.sessions) sessions"
                        ).resolved(in: locale)
                    },
                    isEditable: !service.isPackage
                )
            },
            selection: .single(serviceSelection),
            idPrefix: "sessionPlan.service",
            noneTitle: LocalizedStringResource("sessionPlan.service.none").resolved(in: locale),
            addTitle: "newAppointment.service.new",
            onAdd: { addsService = true },
            onEdit: { serviceRequest = .edit($0) },
            onDelete: { serviceRequest = .delete($0) }
        )
        // Read again after an edit or a deletion: a chosen service that is gone goes back to "No service".
        .serviceChoiceActions($serviceRequest, idPrefix: "sessionPlan.service") {
            Task { await viewModel.servicesDidChange() }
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
            StepperRow(
                value: totalBinding, range: SessionPlanRules.sessionRange, identifier: "sessionPlan.sessionsStepper"
            ) {
                labeled("sessionPlan.sessions", value: formatters.number(draft.totalSessions))
            }
            .frame(minHeight: Spacing.touchTarget)
            divider
            StepperRow(
                value: intervalBinding, range: SessionPlanRules.intervalWeekRange,
                identifier: "sessionPlan.intervalStepper"
            ) {
                labeled("sessionPlan.interval", value: formatters.weeks(draft.intervalWeeks))
            }
            .frame(minHeight: Spacing.touchTarget)
            divider
            StepperRow(
                value: $viewModel.draft.sessionsBefore,
                range: SessionPlanRules.beforeRange(totalSessions: draft.totalSessions),
                identifier: "sessionPlan.beforeStepper"
            ) {
                labeled("sessionPlan.before", value: formatters.number(draft.sessionsBefore))
            }
            .frame(minHeight: Spacing.touchTarget)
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
