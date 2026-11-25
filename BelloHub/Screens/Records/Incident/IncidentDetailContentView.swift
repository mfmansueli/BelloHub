//
//  IncidentDetailContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of a saved incident (WORK-03): when, how serious, what happened, where, what she did and the visit it
/// belongs to, read only; then "Follow up with the client", which she switches off once she has checked in, and the
/// next steps: message the client, book a check visit. Bello Hub never judges the reaction, it only keeps her note.
struct IncidentDetailContentView: View {
    @State private var viewModel: IncidentDetailViewModel
    @State private var agendaSheet: AgendaSheet?
    @Environment(ProfileService.self) private var profile
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(clientID: UUID, incidentID: UUID, vault: VaultService) {
        _viewModel = State(initialValue: IncidentDetailViewModel(
            clientID: clientID, incidentID: incidentID, vault: vault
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
                        Button { dismiss() } label: { Text("common.close") }
                            .accessibilityIdentifier("incidentDetail.closeButton")
                    }
                }
        }
        .task { await viewModel.loadAsync() }
        .agendaSheet(item: $agendaSheet)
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
                facts(incident)
                followUp(incident)
                actions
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
                Text(LocalizedStringResource(
                    "incidentDetail.message", defaultValue: "Message \(viewModel.firstName)"
                ).localized(in: locale))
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
