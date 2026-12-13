//
//  IncidentContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 4.9: a clear, neutral note of a reaction on a line (D163, V2: what happened, how serious, where, what
/// she did, the visit it belongs to), saved to the client's record. After saving it offers a check visit, which opens
/// the agenda's new appointment sheet for the same client.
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
                .onClientMist(viewModel.clientID)
                .navigationTitle(Text("incident.title"))
                .navigationBarTitleDisplayMode(.inline)
        }
        .task { await viewModel.loadAsync() }
        .agendaSheet(item: $agendaSheet)
        .presentationDetents([.large])
        .interactiveDismissDisabled(viewModel.isWorking)
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .form: form
        case .saved: saved.toolbar { closeItem }
        case .loading:
            RecordStateView(prefix: "incident", isMissing: false, errorMessage: nil, retry: viewModel.load)
                .toolbar { closeItem }
        case .missing:
            RecordStateView(prefix: "incident", isMissing: true, errorMessage: nil, retry: viewModel.load)
                .toolbar { closeItem }
        case .failed(let message):
            RecordStateView(prefix: "incident", isMissing: false, errorMessage: message, retry: viewModel.load)
                .toolbar { closeItem }
        }
    }

    /// Outside the form there is nothing to save: the sheet only closes.
    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { dismiss() }
                .accessibilityIdentifier("incident.closeButton")
                .keyboardShortcut(.cancelAction)
        }
    }

    // MARK: - Form

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ScreenIntro("incident.intro")
                if let message = viewModel.saveErrorMessage {
                    ErrorNotice(
                        message: message, actionTitle: "recordHistory.error.dismiss",
                        action: viewModel.dismissSaveError
                    )
                    .accessibilityIdentifier("incident.saveError")
                }
                clientRow
                line
                LiveResultLine(text: liveLine, identifier: "incident.live")
                if !IncidentRules.canSave(viewModel.draft) {
                    Text("incident.needsChoices").font(Typography.footnote).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("incident.needsChoices")
                }
                FooterNote(text: "incident.lockNote", icon: .lock)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("incident.form")
        // Save in the corner (CV-DP3, D271): it was "Save to record" at the bottom.
        .editorToolbar(
            hasChanges: viewModel.draft != IncidentDraft(), canSave: IncidentRules.canSave(viewModel.draft),
            needsChange: false, isSaving: viewModel.isWorking, idPrefix: "incident", onSave: viewModel.save
        )
    }

    /// Where the note will be read (CV-DP3): History, and the visit it belongs to when she chose one.
    private var liveLine: Text {
        guard let record = viewModel.visits.first(where: { $0.id == viewModel.draft.recordID }) else {
            return Text("incident.live")
        }
        let day = visitDay(record)
        return Text(spoken: LocalizedStringResource(
            "incident.live.visit", defaultValue: "Shows in: History, and on the visit of \(day)."
        ), locale: locale)
    }

    private var clientRow: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("incident.client").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            Text(verbatim: viewModel.client?.name ?? "").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                .accessibilityIdentifier("incident.clientName")
        }
    }

    /// Each part with its dot: orange on what she still has to choose, so the next step is the first thing seen.
    private var line: some View {
        let draft = viewModel.draft
        return VStack(alignment: .leading, spacing: 0) {
            IncidentLineSection(title: "incident.what", dot: dot(.symptoms, isFilled: !draft.symptoms.isEmpty)) {
                symptoms
            }
            IncidentLineSection(title: "incident.severity", dot: dot(.severity, isFilled: draft.severity != nil)) {
                IncidentSeverityList(
                    severity: $viewModel.draft.severity, identifierPrefix: "incident.severity"
                )
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("incident.severityPicker")
            }
            IncidentLineSection(title: "incident.area", dot: dot(nil, isFilled: draft.area != nil)) { area }
            IncidentLineSection(title: "incident.did", dot: dot(nil, isFilled: !draft.actions.isEmpty)) { actions }
            IncidentLineSection(dot: dot(nil, isFilled: draft.recordID != nil)) { visit }
            IncidentLineSection(dot: dot(nil, isFilled: !draft.notes.isEmpty)) {
                BelloNoteField(
                    title: Text("incident.notes"), text: $viewModel.draft.notes, prompt: "incident.notesPrompt",
                    isSensitive: true, identifier: "incident.notesField"
                )
            }
            IncidentLineSection(dot: dot(nil, isFilled: draft.followUp), isLast: true) {
                followUp
            }
        }
    }

    private func dot(_ part: IncidentRules.Part?, isFilled: Bool) -> TimelineDot {
        if isFilled { return .area(.clients) }
        return part != nil && part == IncidentRules.next(viewModel.draft) ? .open : .hollow
    }

    private var symptoms: some View {
        OptionCheckList(
            title: Text("incident.what"), options: IncidentSymptom.allCases.map(\.rawValue),
            isSelected: { raw in viewModel.draft.symptoms.contains { $0.rawValue == raw } },
            label: { IncidentSymptom(rawValue: $0)?.title.resolved(in: locale) ?? $0 },
            identifier: { "incident.symptom.\($0)" },
            onTap: { if let symptom = IncidentSymptom(rawValue: $0) { viewModel.toggle(symptom) } },
            showsTitle: false
        )
    }

    /// Five fixed places, optional; tapping the chosen one clears it.
    private var area: some View {
        OptionCheckList(
            title: Text("incident.area"), options: IncidentArea.allCases.map(\.rawValue),
            isSelected: { viewModel.draft.area?.rawValue == $0 },
            label: { IncidentArea(rawValue: $0)?.title.resolved(in: locale) ?? $0 },
            identifier: { "incident.area.\($0)" },
            onTap: { tapped in
                let chosen = OptionChipsRules.tappedSingle(tapped, current: viewModel.draft.area?.rawValue)
                viewModel.draft.area = chosen.flatMap(IncidentArea.init(rawValue:))
            },
            showsTitle: false
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("incident.areaPicker")
    }

    private var actions: some View {
        OptionCheckList(
            title: Text("incident.did"), options: IncidentAction.allCases.map(\.rawValue),
            isSelected: { raw in viewModel.draft.actions.contains { $0.rawValue == raw } },
            label: { IncidentAction(rawValue: $0)?.title.resolved(in: locale) ?? $0 },
            identifier: { "incident.action.\($0)" },
            onTap: { if let action = IncidentAction(rawValue: $0) { viewModel.toggle(action) } },
            showsTitle: false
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
        .environment(\.isOnMist, false)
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
        .environment(\.isOnMist, false)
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
                    defaultValue: "Added to \(name)'s record with today's date and time."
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
