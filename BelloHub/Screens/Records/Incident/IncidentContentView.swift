//
//  IncidentContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 4.9: a clear, neutral note of a reaction (what happened, how serious, where, what she did, the visit it
/// belongs to), saved to the client's record. After saving it offers a check visit, which opens the agenda's new
/// appointment sheet for the same client.
struct IncidentContentView: View {
    @State private var viewModel: IncidentViewModel
    @State private var agendaSheet: AgendaSheet?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        clientID: UUID, appointmentID: UUID?, recordID: UUID? = nil, prefill: IncidentPrefill? = nil,
        vault: VaultService, locale: Locale, remind: (@MainActor (UUID, UUID) async -> Void)? = nil
    ) {
        _viewModel = State(initialValue: IncidentViewModel(
            clientID: clientID, appointmentID: appointmentID, recordID: recordID, prefill: prefill, vault: vault,
            remind: remind,
            resolve: { $0.resolved(in: locale) }
        ))
    }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(Text("incident.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("incident.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        .task { await viewModel.loadAsync() }
        .agendaSheet(item: $agendaSheet)
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
        .interactiveDismissDisabled(viewModel.isWorking)
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .form: form
        case .saved: saved
        case .loading: RecordStateView(prefix: "incident", isMissing: false, errorMessage: nil, retry: viewModel.load)
        case .missing: RecordStateView(prefix: "incident", isMissing: true, errorMessage: nil, retry: viewModel.load)
        case .failed(let message):
            RecordStateView(prefix: "incident", isMissing: false, errorMessage: message, retry: viewModel.load)
        }
    }

    // MARK: - Form

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("incident.intro").font(Typography.meta).foregroundStyle(Palette.ink2)
                if let message = viewModel.saveErrorMessage {
                    ErrorNotice(
                        message: message, actionTitle: "recordHistory.error.dismiss",
                        action: viewModel.dismissSaveError
                    )
                    .accessibilityIdentifier("incident.saveError")
                }
                clientRow
                symptoms
                severity
                area
                actions
                visit
                BelloNoteField(
                    title: Text("incident.notes"), text: $viewModel.draft.notes, prompt: "incident.notesPrompt",
                    isSensitive: true, identifier: "incident.notesField"
                )
                followUp
                FooterNote(text: "incident.lockNote", icon: .lock)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("incident.form")
        .safeAreaInset(edge: .bottom) { saveBar }
    }

    private var clientRow: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("incident.client").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            Text(verbatim: viewModel.client?.name ?? "").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                .accessibilityIdentifier("incident.clientName")
        }
    }

    private var symptoms: some View {
        ChoiceChips(
            title: "incident.what", options: IncidentSymptom.allCases,
            isSelected: { viewModel.draft.symptoms.contains($0) }, label: { $0.title.resolved(in: locale) },
            identifier: { "incident.symptom.\($0.rawValue)" }, onSelect: { viewModel.toggle($0) }
        )
    }

    /// Three peers (D108 rule 3): segmented; the inline menu at the accessibility text sizes.
    private var severity: some View {
        // None is chosen for her (CLI-05): no segment is on until she picks one; the menu row reads "Choose".
        SegmentedChoiceRow(
            title: "incident.severity", selection: $viewModel.draft.severity,
            options: IncidentSeverity.allCases.map(Optional.some),
            label: { $0?.title.resolved(in: locale) ?? LocalizedStringResource("choice.choose").resolved(in: locale) },
            identifier: "incident.severityPicker"
        )
    }

    /// Five fixed places, optional (D108 rule 4): the inline menu, "None" first.
    private var area: some View {
        MenuRow(
            title: "incident.area", selection: $viewModel.draft.area,
            value: viewModel.draft.area?.title.resolved(in: locale)
                ?? LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale)
        ) {
            Text("choice.none").tag(IncidentArea?.none)
            ForEach(IncidentArea.allCases) { place in
                Text(place.title.localized(in: locale)).tag(IncidentArea?.some(place))
            }
        }
        .padding(.horizontal, Spacing.md)
        .belloCard(cornerRadius: Radius.tile)
        .accessibilityIdentifier("incident.areaPicker")
    }

    private var actions: some View {
        ChoiceChips(
            title: "incident.did", options: IncidentAction.allCases,
            isSelected: { viewModel.draft.actions.contains($0) }, label: { $0.title.resolved(in: locale) },
            identifier: { "incident.action.\($0.rawValue)" }, onSelect: { viewModel.toggle($0) }
        )
    }

    /// The visit the note belongs to (D108: a row that pushes her visits of this client). "No visit" is a real
    /// choice: a reaction can be reported by phone days later.
    private var visit: some View {
        ChoiceLink(
            title: LocalizedStringResource("incident.visit"), value: chosenVisit,
            placeholder: LocalizedStringResource("incident.visit.none"), identifier: "incident.visitPicker"
        ) {
            visitList
        }
        .belloCard(cornerRadius: Radius.tile)
    }

    private var visitList: some View {
        ChoiceListView(
            title: LocalizedStringResource("incident.visit"),
            options: viewModel.visits.map {
                ChoiceOption(id: $0.id, title: $0.serviceName, subtitle: visitDay($0))
            },
            selection: .single($viewModel.draft.recordID),
            idPrefix: "incident.visit",
            noneTitle: LocalizedStringResource("incident.visit.none").resolved(in: locale)
        )
    }

    /// The chosen visit as the list shows it; nil reads "No visit".
    private var chosenVisit: String? {
        viewModel.visits.first { $0.id == viewModel.draft.recordID }.map(visitTitle)
    }

    private func visitTitle(_ record: TreatmentRecord) -> String {
        "\(record.serviceName) · \(visitDay(record))"
    }

    /// The visit day when she noted one, else the day it was written.
    private func visitDay(_ record: TreatmentRecord) -> String {
        (record.performedAt ?? record.createdAt)
            .formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale))
    }

    private var followUp: some View {
        ToggleRow(
            title: LocalizedStringResource("incident.followUp").resolved(in: locale),
            subtitle: (viewModel.remindsTomorrow
                ? LocalizedStringResource("incident.followUp.detail")
                : LocalizedStringResource("incident.followUp.detailNoAlerts")).resolved(in: locale),
            isOn: $viewModel.draft.followUp, identifier: "incident.followUpToggle"
        )
        .belloCard(cornerRadius: Radius.tile)
    }

    private var saveBar: some View {
        FlowBottomBar {
            Button { viewModel.save() } label: { Text("incident.save") }
                .buttonStyle(.belloPrimary)
                .buttonLoading(viewModel.isWorking)
                // The choices only: while it saves, the loading button ignores taps without looking greyed out.
                .disabled(!IncidentRules.canSave(viewModel.draft))
                .accessibilityIdentifier("incident.saveButton")
            if !IncidentRules.canSave(viewModel.draft) {
                Text("incident.needsChoices").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    // MARK: - Saved

    private var saved: some View {
        let name = viewModel.client?.name.split(separator: " ").first.map(String.init) ?? ""
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SuccessSeal().padding(.top, Spacing.xl).announcesScreen("incident.saved.title")
                Text("incident.saved.title").font(Typography.title).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("incident.saved.title")
                Text(spoken: LocalizedStringResource(
                    "incident.saved.message",
                    defaultValue: "\(name)'s record now has this note, with today's date and time."
                ), locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                Button {
                    agendaSheet = .newAppointment(
                        clientID: viewModel.clientID, startsAt: nil, prefill: viewModel.checkVisitPrefill
                    )
                } label: {
                    Text("incident.saved.bookCheck")
                }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("incident.bookCheckButton")
                Button { dismiss() } label: { Text("incident.saved.done") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("incident.doneButton")
            }
            .padding(.horizontal, Spacing.gutter)
        }
        .accessibilityIdentifier("incident.saved")
    }
}
