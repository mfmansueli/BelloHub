//
//  AppointmentMoreSection.swift
//  BelloHub
//

import SwiftUI

/// The end of a booking (D166): one card with the ways on (the no-show history, the client's Documents, which say
/// whether a consent is missing, D172) and the safe actions that are not round, then No-show and Cancel as red words,
/// since their sheets confirm a destructive step. It decides nothing: it draws what it is given and reports the tap.
struct AppointmentMoreSection: View {
    let clientID: UUID
    /// Her rows of `AppointmentRoundActions`.
    let actions: [AppointmentAction]
    var showsNoShowHistory = false
    /// Nil until the checks are read.
    var isConsentMissing: Bool?
    let isWorking: Bool
    let onOpenHealth: () -> Void
    let onAction: (AppointmentAction) -> Void

    private var safe: [AppointmentAction] { actions.filter { !$0.isDestructive } }

    private var destructive: [AppointmentAction] { actions.filter(\.isDestructive) }

    var body: some View {
        VStack(spacing: Spacing.sm) {
            if showsNoShowHistory || isConsentMissing != nil || !safe.isEmpty {
                ListCard {
                    if showsNoShowHistory { noShowHistory }
                    if let isConsentMissing { health(isConsentMissing: isConsentMissing) }
                    ForEach(safe, id: \.self) { action in
                        button(action) {
                            SettingsRow(
                                icon: action.icon, area: action.area, title: Text(action.title),
                                showsChevron: action.opensSomething
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .environment(\.isOnMist, false)
            }
            VStack(spacing: 0) {
                ForEach(destructive, id: \.self) { action in
                    button(action) { Text(action.title) }.buttonStyle(.belloTertiary)
                }
            }
        }
    }

    private var noShowHistory: some View {
        NavigationLink(value: AgendaRoute.noShowHistory(clientID: clientID)) {
            SettingsRow(
                icon: .clock, area: .agenda, title: Text("appointment.noShowHistory.title"), showsChevron: true
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("appointment.noShowHistoryRow")
    }

    private func health(isConsentMissing: Bool) -> some View {
        Button(action: onOpenHealth) {
            SettingsRow(
                icon: .shield, area: .clients, title: Text("clientRecord.section.documents"),
                subtitle: isConsentMissing ? Text("preVisit.consent.none") : nil, showsChevron: true
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("appointment.healthLink")
    }

    private func button(_ action: AppointmentAction, @ViewBuilder label: () -> some View) -> some View {
        Button(role: action.isDestructive ? .destructive : nil, action: { onAction(action) }, label: label)
            .disabled(isWorking)
            .accessibilityIdentifier("appointment.\(action.rawValue)Button")
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        AppointmentMoreSection(
            clientID: UUID(), actions: [.runningLate, .noShow, .cancel], showsNoShowHistory: true,
            isConsentMissing: true, isWorking: false, onOpenHealth: {}, onAction: { _ in }
        )
        .padding()
        .background(MistBackdrop())
    }
}
#endif
