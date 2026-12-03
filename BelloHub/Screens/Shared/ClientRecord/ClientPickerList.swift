//
//  ClientPickerList.swift
//  BelloHub
//

import SwiftUI

/// Her clients to pick one from, with search and "New client" first: the list of `ClientPickerSheet`, and of any flow
/// that asks who it is for inside its own stack. A caller may add a line under each name and put the latest clients
/// first; with an empty list it offers the new client.
struct ClientPickerList: View {
    /// What a row says under the name, and whether it is worth a second look.
    struct Detail: Equatable {
        let text: String
        var isAttention = false
    }

    /// Clients shown first, in this order, under "Recent".
    var recentIDs: [UUID] = []
    var detail: (Client) -> Detail? = { _ in nil }
    let onPick: (Client) -> Void

    @Environment(AgendaDigestService.self) private var digest
    @Environment(ProfileService.self) private var profile
    @Environment(VaultService.self) private var vault
    @Environment(ClientRegistrationService.self) private var registration
    @Environment(ToastService.self) private var toasts: ToastService?
    @State private var query = ""
    @State private var addsClient = false
    /// The client just added, picked once the new-client sheet is gone.
    @State private var added: UUID?
    @State private var regions = (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: [])

    private var clients: [Client] {
        ClientSearch.filter(
            digest.clients.filter { !$0.isArchived }, query: query, tags: profile.tags, client: { $0 }
        )
    }

    /// The recent clients while she is not searching; a search is one list.
    private var recent: [Client] {
        guard query.isEmpty else { return [] }
        return recentIDs.compactMap { id in clients.first { $0.id == id } }
    }

    private var others: [Client] {
        let shown = Set(recent.map(\.id))
        return clients.filter { !shown.contains($0.id) }
    }

    var body: some View {
        content
            .background(Palette.bg)
            .searchable(text: $query, prompt: Text("clientPicker.search"))
            .belloSheet(isPresented: $addsClient, onDismiss: pickAdded) { newClient }
    }

    @ViewBuilder
    private var content: some View {
        if clients.isEmpty {
            EmptyState(
                icon: .user,
                title: query.isEmpty ? "clientPicker.empty.title" : "clientPicker.noMatch.title",
                message: query.isEmpty ? "clientPicker.empty.message" : "clientPicker.noMatch.message",
                actions: [
                    .primary(Text("newAppointment.client.new"), icon: .plus, id: "clientPicker.newClientButton") {
                        addsClient = true
                    }
                ]
            )
            .accessibilityIdentifier("clientPicker.empty")
            .centeredOnScreen()
        } else {
            List {
                Button { addsClient = true } label: { AddRowLabel(title: "newAppointment.client.new") }
                    .listRowBackground(Palette.surface)
                    .accessibilityIdentifier("clientPicker.newClientButton")
                if recent.isEmpty {
                    rows(others)
                } else {
                    Section { rows(recent) } header: { Text("clientPicker.recent") }
                    if !others.isEmpty {
                        Section { rows(others) } header: { Text("clientPicker.all") }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .accessibilityIdentifier("clientPicker.list")
        }
    }

    private func rows(_ clients: [Client]) -> some View {
        ForEach(clients) { client in
            Button { onPick(client) } label: { row(client) }
                .listRowBackground(Palette.surface)
                .accessibilityIdentifier("clientPicker.client.\(client.id.uuidString)")
        }
    }

    private var newClient: some View {
        NewClientView(
            vault: vault, profile: profile, registrar: registration, regions: regions, toasts: toasts,
            onFinish: { finish in
                if case .registered(let id) = finish { added = id }
                addsClient = false
            },
            onOpenExisting: { id in
                added = id
                addsClient = false
            },
            onViewClients: { addsClient = false }
        )
    }

    private func row(_ client: Client) -> some View {
        let detail = detail(client)
        return HStack(spacing: Spacing.row) {
            PhotoAvatar(name: client.name, ownerID: client.id, size: 36)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: client.name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                if let detail {
                    Text(verbatim: detail.text)
                        .font(Typography.meta)
                        .foregroundStyle(detail.isAttention ? Palette.amberText : Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: Spacing.sm)
        }
        .frame(minHeight: Spacing.touchTarget)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// The new client is not in the digest yet when the sheet closes, so she is read from the vault. A read that
    /// fails leaves her saved but not picked: the toast says so, and she is in the list (C23).
    private func pickAdded() {
        guard let id = added else { return }
        added = nil
        Task {
            guard let client = try? await vault.repository?.client(id: id) else {
                toasts?.show(
                    String(interface: LocalizedStringResource(
                        "toast.clients.pickFromList", defaultValue: "Added · pick from the list"
                    )),
                    kind: .problem, feedback: .needsAttention
                )
                return
            }
            onPick(client)
        }
    }
}
