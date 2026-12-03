//
//  ClientPickerList.swift
//  BelloHub
//

import SwiftUI

/// Her clients to pick one from, with search on top and "New client" as the bar's plus: the list of
/// `ClientPickerSheet`, and of any flow that asks who it is for inside its own stack (1R). A caller may add a line and
/// a chip under each name and put the latest clients first; with an empty list it offers the new client.
struct ClientPickerList: View {
    /// What a row says under the name, and the chip of something still open.
    struct Detail {
        let text: String
        var chip: LocalizedStringKey?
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
            .searchable(
                text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: Text("clientPicker.search")
            )
            .toolbar { newClientButton }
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
                if recent.isEmpty {
                    rows(others)
                } else {
                    Section { rows(recent) } header: { header("clientPicker.recent") }
                    if !others.isEmpty {
                        Section { rows(others) } header: { header("clientPicker.all") }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .accessibilityIdentifier("clientPicker.list")
        }
    }

    /// With no client the empty state has its own button.
    @ToolbarContentBuilder
    private var newClientButton: some ToolbarContent {
        if !clients.isEmpty {
            ToolbarItem(placement: .primaryAction) {
                Button { addsClient = true } label: { Image(icon: .plus) }
                    .accessibilityLabel(Text("newAppointment.client.new"))
                    .accessibilityIdentifier("clientPicker.newClientButton")
            }
        }
    }

    private func header(_ title: LocalizedStringKey) -> some View {
        SectionHeader(title, placement: .inline)
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0))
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
        return ListRowContent(title: Text(verbatim: client.name), accessories: [.chevron]) {
            PhotoAvatar(name: client.name, ownerID: client.id, size: 44).fixedAvatarText()
        } details: {
            if let detail { Text(verbatim: detail.text) }
        } badges: {
            if let chip = detail?.chip { StatusChip(label: chip, style: StatusPalette.info) }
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
