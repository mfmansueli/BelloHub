//
//  IncidentDetailContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of a saved incident (WORK-03): when, how serious, what happened, where, what she did and the visit it
/// belongs to; for 24 hours after saving an Edit button turns these into fields (D70), then they are read only. Then
/// "Follow up with the client", which she switches off once she has checked in, and the next steps: message the
/// client, book a check visit. Bello Hub never judges the reaction, it only keeps her note.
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
                .background(Palette.bg)
                .navigationTitle(Text("incidentDetail.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        if viewModel.isEditing {
                            Button { viewModel.cancelEditing() } label: { Text("common.cancel") }
                                .accessibilityIdentifier("incidentDetail.edit.cancelButton")
                                .keyboardShortcut(.cancelAction)
                        } else {
                            Button { dismiss() } label: { Text("common.close") }
                                .accessibilityIdentifier("incidentDetail.closeButton")
                                .keyboardShortcut(.cancelAction)
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if viewModel.isEditing {
                            Button { viewModel.saveEdit() } label: { Text("patch.saveChanges") }
                                .disabled(!viewModel.canSaveEdit)
                                .accessibilityIdentifier("incidentDetail.edit.saveButton")
                                .keyboardShortcut(.defaultAction)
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
        .presentationBackground(Palette.bg)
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
        HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: viewModel.client?.name ?? "").font(Typography.subtitle).foregroundStyle(Palette.ink)
                Text(verbatim: formatters.dateTime(incident.occurredAt))
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            Spacer(minLength: Spacing.sm)
            IncidentSeverityChip(severity: incident.severity)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("incidentDetail.header")
    }

    private func facts(_ incident: Incident) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            fact("incident.what", incident.symptoms, identifier: "incidentDetail.what")
            fact("incident.area", incident.area, identifier: "incidentDetail.area")
            fact("incident.did", incident.actionTaken, identifier: "incidentDetail.did")
            fact("incident.visit", viewModel.visit.map(visitTitle), identifier: "incidentDetail.visit")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
    }

    @ViewBuilder
    private func fact(_ title: LocalizedStringKey, _ value: String?, identifier: String) -> some View {
        if let value, !value.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title).font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                Text(verbatim: value).font(Typography.body).foregroundStyle(Palette.ink)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(identifier)
        }
    }

    /// D70: the fields of the note while she changes it; the visit and the follow-up are not part of the edit.
    @ViewBuilder
    private var editForm: some View {
        if let draft = viewModel.editDraft {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ChoiceChips(
                    title: "incident.severity", options: IncidentSeverity.allCases,
                    isSelected: { draft.severity == $0 }, label: { $0.title.resolved(in: locale) },
                    identifier: { "incidentDetail.edit.severity.\($0.rawValue)" },
                    onSelect: { viewModel.editDraft?.severity = $0 }
                )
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
