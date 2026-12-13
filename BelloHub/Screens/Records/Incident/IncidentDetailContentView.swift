//
//  IncidentDetailContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of a saved incident (WORK-03, D163 V2): when, how serious, then on a line what happened, where, what she
/// did and the visit it belongs to; for 24 hours after saving an Edit button turns these into fields (D70), then they
/// are read only. Then "Follow up with the client", which she switches off once she has checked in, and the next
/// steps: message the client, book a check visit. Bello Hub never judges the reaction, it only keeps her note.
struct IncidentDetailContentView: View {
    @State private var viewModel: IncidentDetailViewModel
    @State private var agendaSheet: AgendaSheet?
    @Environment(ProfileService.self) private var profile
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        clientID: UUID, incidentID: UUID, vault: VaultService,
        remind: (@MainActor (UUID, UUID) async -> Void)? = nil,
        cancelReminder: (@MainActor (UUID) async -> Void)? = nil,
        toasts: ToastService? = nil
    ) {
        _viewModel = State(initialValue: IncidentDetailViewModel(
            clientID: clientID, incidentID: incidentID, vault: vault, remind: remind, cancelReminder: cancelReminder,
            toasts: toasts
        ))
    }

    private var formatters: Formatters {
        let timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    var body: some View {
        NavigationStack {
            content
                .onClientMist(viewModel.clientID)
                .navigationTitle(Text("incidentDetail.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        if viewModel.isEditing {
                            Button(role: .cancel) { viewModel.cancelEditing() }
                                .accessibilityIdentifier("incidentDetail.edit.cancelButton")
                                .keyboardShortcut(.cancelAction)
                        } else {
                            Button(role: .close) { dismiss() }
                                .accessibilityIdentifier("incidentDetail.closeButton")
                                .keyboardShortcut(.cancelAction)
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if viewModel.isEditing {
                            ToolbarConfirmButton(title: Text("common.save")) { viewModel.saveEdit() }
                                .disabled(!viewModel.canSaveEdit)
                                .accessibilityIdentifier("incidentDetail.edit.saveButton")
                        } else if viewModel.canEdit {
                            Button { viewModel.startEditing() } label: { Text("clientProfile.edit") }
                                .accessibilityIdentifier("incidentDetail.editButton")
                        }
                    }
                }
                .interactiveDismissDisabled(viewModel.isEditing)
        }
        .task { await viewModel.loadAsync() }
        .agendaSheet(item: $agendaSheet)
        // "Note saved" shows here: the sheet stays open, back in reading mode.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loaded:
            if let incident = viewModel.incident { details(incident) }
        case .loading:
            RecordStateView(prefix: "incidentDetail", isMissing: false, errorMessage: nil, retry: viewModel.load)
        case .missing:
            RecordStateView(prefix: "incidentDetail", isMissing: true, errorMessage: nil, retry: viewModel.load)
        case .failed(let message):
            RecordStateView(prefix: "incidentDetail", isMissing: false, errorMessage: message, retry: viewModel.load)
        }
    }

    // MARK: - Details

    private func details(_ incident: Incident) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if let message = viewModel.saveErrorMessage {
                    ErrorNotice(
                        message: message, actionTitle: "recordHistory.error.dismiss",
                        action: viewModel.dismissSaveError
                    )
                    .accessibilityIdentifier("incidentDetail.saveError")
                }
                header(incident)
                if viewModel.editDraft != nil {
                    editForm
                } else {
                    facts(incident)
                }
                lockLine(incident)
                if !viewModel.isEditing {
                    followUp(incident)
                    actions
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("incidentDetail.form")
    }

    private func header(_ incident: Incident) -> some View {
        // The severity under the name and the time, never beside them (ROW-1).
        ListRowContent(title: Text(verbatim: viewModel.client?.name ?? ""), titleFont: Typography.subtitle) {
            Text(verbatim: formatters.dateTime(incident.occurredAt))
        } badges: {
            IncidentSeverityChip(severity: incident.severity)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("incidentDetail.header")
    }

    private func facts(_ incident: Incident) -> some View {
        let facts = [
            Fact(id: "incidentDetail.what", title: "incident.what", value: incident.symptoms),
            Fact(id: "incidentDetail.area", title: "incident.area", value: incident.area),
            Fact(id: "incidentDetail.did", title: "incident.did", value: incident.actionTaken),
            Fact(id: "incidentDetail.visit", title: "incident.visit", value: viewModel.visit.map(visitTitle))
        ].filter { $0.value?.isEmpty == false }
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(facts) { fact in
                TimelineRow(
                    dot: fact.id == facts.first?.id ? .alert : .area(.clients), isLast: fact.id == facts.last?.id
                ) {
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(fact.title).font(Typography.meta).foregroundStyle(Palette.ink2)
                        Text(verbatim: fact.value ?? "").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier(fact.id)
                }
            }
        }
    }

    private struct Fact: Identifiable {
        let id: String
        let title: LocalizedStringKey
        let value: String?
    }

    /// D70: the fields of the note while she changes it; the visit and the follow-up are not part of the edit.
    @ViewBuilder
    private var editForm: some View {
        if let draft = viewModel.editDraft {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    FieldHeader(title: Text("incident.severity")) { EmptyView() }
                    IncidentSeverityList(
                        severity: Binding(
                            get: { draft.severity },
                            set: { if let chosen = $0 { viewModel.editDraft?.severity = chosen } }
                        ),
                        identifierPrefix: "incidentDetail.edit.severity"
                    )
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("incidentDetail.edit.severityPicker")
                }
                BelloNoteField(
                    title: Text("incident.what"), text: draftText(\.what), isSensitive: true,
                    identifier: "incidentDetail.edit.whatField"
                )
                BelloTextField(
                    title: "incident.area", text: draftText(\.area), isSensitive: true,
                    identifier: "incidentDetail.edit.areaField"
                )
                BelloNoteField(
                    title: Text("incident.did"), text: draftText(\.did), isSensitive: true,
                    identifier: "incidentDetail.edit.didField"
                )
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("incidentDetail.editForm")
        }
    }

    /// A field of the edit form. Not `Binding($viewModel.editDraft)`: that binding force-unwraps, and the fields still
    /// read it for a moment after Save or Cancel sets the draft to nil, which crashed the app.
    private func draftText(_ field: WritableKeyPath<IncidentEditRules.Draft, String>) -> Binding<String> {
        Binding(
            get: { viewModel.editDraft?[keyPath: field] ?? "" },
            set: { viewModel.editDraft?[keyPath: field] = $0 }
        )
    }

    /// Until when the note can change, or that it is kept as written (D70).
    private func lockLine(_ incident: Incident) -> some View {
        let text: LocalizedStringResource = if viewModel.canEdit {
            LocalizedStringResource(
                "incidentDetail.editableUntil",
                defaultValue: "You can change this note until \(formatters.dateTime(incident.lockedAt))."
            ).localized(in: locale)
        } else {
            LocalizedStringResource("incidentDetail.locked").localized(in: locale)
        }
        return Label { Text(text) } icon: { Image(icon: .lock) }
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("incidentDetail.lockLine")
    }

    private func visitTitle(_ record: TreatmentRecord) -> String {
        let day = record.performedAt ?? record.createdAt
        return "\(record.serviceName) · \(formatters.shortDate(day))"
    }

    private func followUp(_ incident: Incident) -> some View {
        ToggleRow(
            title: LocalizedStringResource("incident.followUp").resolved(in: locale),
            subtitle: LocalizedStringResource("incidentDetail.followUp.detail").resolved(in: locale),
            isOn: Binding(get: { incident.needsFollowUp }, set: { viewModel.setFollowUp($0) }),
            identifier: "incidentDetail.followUpToggle"
        )
        .belloCard(cornerRadius: Radius.tile)
        .environment(\.isOnMist, false)
    }

    private var actions: some View {
        VStack(spacing: Spacing.sm) {
            Button {
                agendaSheet = .clientMessage(ClientMessageRequest(clientID: viewModel.clientID, kind: .general))
            } label: {
                Text(spoken: LocalizedStringResource(
                    "incidentDetail.message", defaultValue: "Message \(viewModel.firstName)"
                ), locale: locale)
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("incidentDetail.messageButton")
            Button {
                agendaSheet = .newAppointment(
                    clientID: viewModel.clientID, startsAt: nil, prefill: viewModel.checkVisitPrefill
                )
            } label: { Text("incident.saved.bookCheck") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("incidentDetail.bookCheckButton")
        }
    }
}
