//
//  ClientsTabView.swift
//  BelloHub
//

import SwiftUI

/// The Clients tab: its own `NavigationStack` over a typed route (`ClientsRoute`), the new-client and import sheets
/// and the wiring between the screens. The Services it needs are read from the environment here, once, and handed
/// to the screens, which build their own ViewModels from them (CLAUDE.md section 2: screens never create Services).
struct ClientsTabView: View {
    private enum Sheet: String, Identifiable {
        case newClient
        case importClients

        var id: String { rawValue }
    }

    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ClientRegistrationService.self) private var registration
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    // A `NavigationPath`, not `[ClientsRoute]`: the stack also pushes `RecordRoute` (a visit's details) and
    // `AgendaRoute` (an appointment, a session plan), whose destinations come from `.recordDestinations()` and
    // `.agendaDestinations()`.
    // Kept in `MainNavigation` (when there is one), so a tapped notification can open a client here (T1).
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @State private var localPath = NavigationPath()
    @State private var recordSheet: RecordSheet?
    @State private var agendaSheet: AgendaSheet?
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var sheet: Sheet?
    /// "Save and book": New appointment opens for this client once the new-client sheet is gone (one sheet at a time).
    @State private var booksNext: UUID?
    /// A30 (D237): the client she just saved; her record offers the health form until she sends it or says later.
    @State private var healthFormFor: UUID?

    var body: some View {
        NavigationStack(path: pathBinding) {
            ClientsView(
                vault: vault, profile: profile, onAdd: { sheet = .newClient }, onImport: { sheet = .importClients },
                onOpenWinBack: { path.append(AgendaRoute.winBack) },
                onMessage: { agendaSheet = .clientMessage(ClientMessageRequest(clientID: $0, kind: .general)) },
                onBook: { agendaSheet = .newAppointment(clientID: $0, startsAt: nil) }
            )
            .navigationDestination(for: ClientsRoute.self) { destination($0) }
            .recordDestinations()
            .agendaDestinations()
        }
        .recordSheet(item: $recordSheet)
        .onAppear(perform: showRequestedRecordSheet)
        .onChange(of: navigation?.clientsRecordSheet) { showRequestedRecordSheet() }
        .agendaSheet(item: $agendaSheet)
        .treatmentFlow(item: $visitFlow)
        .belloSheet(item: $sheet, onDismiss: openPendingBooking) { sheet in
            switch sheet {
            case .newClient: newClient
            case .importClients: ImportClientsView(onViewClients: { self.sheet = nil })
            }
        }
    }

    private var path: NavigationPath {
        get { navigation?.clientsPath ?? localPath }
        nonmutating set {
            if let navigation { navigation.clientsPath = newValue } else { localPath = newValue }
        }
    }

    private var pathBinding: Binding<NavigationPath> {
        Binding(get: { path }, set: { path = $0 })
    }

    // MARK: - Destinations

    @ViewBuilder
    private func destination(_ route: ClientsRoute) -> some View {
        switch route {
        case .profile(let clientID):
            ClientProfileView(
                clientID: clientID, vault: vault, profile: profile, onOpen: { path.append($0) },
                onRecord: { path.append($0) }, onRecordSheet: { recordSheet = $0 },
                onVisitFlow: { visitFlow = $0 }, onAgendaSheet: { agendaSheet = $0 },
                onHealthFormStep: healthFormFor == clientID ? { healthFormFor = nil } : nil
            )
        case .edit(let clientID):
            ClientEditView(
                clientID: clientID, vault: vault, profile: profile, registrar: registration,
                toasts: toasts, outbound: inbox?.queue, onFinish: didFinishEditing,
                onOpenExisting: { path.append(ClientsRoute.profile(clientID: $0)) },
                onMerged: { path.removeLast() }, onDeleted: { path = NavigationPath() }
            )
        case .knowledge(let clientID):
            ClientKnowledgeView(
                clientID: clientID, vault: vault, registrar: registration, toasts: toasts,
                onFinish: { path.removeLast() }
            )
        case .healthAnswer(let clientID, let formID):
            HealthFormAnswerView(clientID: clientID, formID: formID)
        case .sessionPlan(let clientID, let planID):
            SessionPlanView(clientID: clientID, planID: planID)
        }
    }

    private var newClient: some View {
        NewClientView(
            vault: vault, profile: profile, registrar: registration, toasts: toasts,
            onFinish: didFinishAdding,
            onOpenExisting: { existingID in
                sheet = nil
                path.append(ClientsRoute.profile(clientID: existingID))
            },
            onViewClients: { sheet = nil },
            onSaveAndBook: { clientID in
                booksNext = clientID
                sheet = nil
                path.append(ClientsRoute.profile(clientID: clientID))
            }
        )
    }

    /// A tapped reminder asked for a note over the client it pushed (JOURNEY-14): shown here, then cleared.
    private func showRequestedRecordSheet() {
        guard let requested = navigation?.clientsRecordSheet else { return }
        navigation?.clientsRecordSheet = nil
        recordSheet = requested
    }

    private func openPendingBooking() {
        guard let clientID = booksNext else { return }
        booksNext = nil
        agendaSheet = .newAppointment(clientID: clientID, startsAt: nil)
    }

    // MARK: - Where each ending goes

    /// A new client opens her profile; anything else the sheet ended with just closes it.
    private func didFinishAdding(_ finish: ClientFormViewModel.Finish) {
        sheet = nil
        if case .registered(let clientID) = finish {
            healthFormFor = clientID
            path.append(ClientsRoute.profile(clientID: clientID))
        }
    }

    /// Saving or restoring goes back to the profile; archiving leaves the profile of someone now out of the lists,
    /// so it goes back to the list.
    private func didFinishEditing(_ finish: ClientFormViewModel.Finish) {
        switch finish {
        case .archived: path = NavigationPath()
        case .registered, .updated, .restored: if !path.isEmpty { path.removeLast() }
        }
    }
}
