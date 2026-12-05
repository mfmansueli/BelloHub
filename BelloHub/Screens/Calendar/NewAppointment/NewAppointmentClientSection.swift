//
//  NewAppointmentClientSection.swift
//  BelloHub
//

import SwiftUI

/// Who the visit is for (D108): up to three recent clients as one-tap shortcuts until one is chosen, then one Client
/// row (with her avatar once chosen) that pushes the searchable list of every client, "New client" first.
struct NewAppointmentClientSection: View {
    @Bindable var viewModel: NewAppointmentViewModel
    /// Her tags: the client search also finds a client by tag, as the Clients tab does.
    let tags: [Tag]
    let onNewClient: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if !viewModel.recentClients.isEmpty { recents }
            ChoiceLink(
                title: LocalizedStringResource("newAppointment.section.client"),
                value: viewModel.selectedClient?.name,
                identifier: "newAppointment.clientRow"
            ) {
                if let client = viewModel.selectedClient {
                    PhotoAvatar(name: client.name, ownerID: client.id, size: 36)
                }
            } destination: {
                clientList
            }
            .belloCard(cornerRadius: Radius.tile)
            .environment(\.isOnMist, false)
        }
        .padding(.top, Spacing.md)
    }

    // MARK: - Parts

    private var recents: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("newAppointment.recent.title")
                .font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                ForEach(Array(viewModel.recentClients.enumerated()), id: \.element.id) { index, client in
                    Button { viewModel.selectClient(client.id) } label: {
                        HStack(spacing: Spacing.sm) {
                            PhotoAvatar(name: client.name, ownerID: client.id, size: 28)
                            Text(verbatim: client.name)
                        }
                    }
                    .buttonStyle(.belloChip(selected: false))
                    .accessibilityIdentifier("newAppointment.recent.\(index)")
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("newAppointment.recent")
    }

    private var clientList: some View {
        let byID = Dictionary(viewModel.clients.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return ChoiceListView(
            title: LocalizedStringResource("clientPicker.title"),
            options: viewModel.choosableClients.map {
                ChoiceOption(id: $0.id, title: $0.name, avatarOwnerID: $0.id)
            },
            selection: .single(Binding(
                get: { viewModel.clientID },
                set: { id in if let id { viewModel.selectClient(id) } }
            )),
            idPrefix: "newAppointment.client",
            addTitle: "newAppointment.client.new",
            onAdd: onNewClient,
            emptyIcon: .user,
            emptyTitle: "clientPicker.empty.title",
            emptyMessage: "newAppointment.clientList.empty.message",
            isLoading: !viewModel.hasLoaded,
            errorMessage: viewModel.errorMessage,
            retry: viewModel.load,
            matches: { option, query in
                byID[option.id].map { ClientSearch.matches($0, query: query, tags: tags) } ?? false
            }
        )
    }
}
