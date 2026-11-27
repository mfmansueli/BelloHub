//
//  ClientPickerSheet.swift
//  BelloHub
//

import SwiftUI

/// "Register visit" from Home: she picks the client (search by name, tag or phone, the client list's own rule), then
/// the visit form opens for her with no booking, as a walk-in or an earlier visit written now. Archived clients are
/// not offered. Reads the clients `AgendaDigestService` already holds; nothing clinical is shown or searched.
/// "New client" sits on top of the list and in the empty state (CLI-19): a first-time walk-in is added without
/// leaving the flow, and saving her picks her.
struct ClientPickerSheet: View {
    let onPick: (Client) -> Void
    @Environment(AgendaDigestService.self) private var digest
    @Environment(ProfileService.self) private var profile
    @Environment(VaultService.self) private var vault
    @Environment(ClientRegistrationService.self) private var registration
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.dismiss) private var dismiss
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

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(Text("clientPicker.title"))
                .navigationBarTitleDisplayMode(.inline)
                .searchable(text: $query, prompt: Text("clientPicker.search"))
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: { Text("common.cancel") }
                            .accessibilityIdentifier("clientPicker.cancelButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        // "Added · pick from the list" shows here, over the list she picks from (C23).
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
        .sheet(isPresented: $addsClient, onDismiss: pickAdded) { newClient }
    }

    @ViewBuilder
    private var content: some View {
        if clients.isEmpty {
            VStack(spacing: Spacing.md) {
                EmptyState(
                    icon: .user,
                    title: query.isEmpty ? "clientPicker.empty.title" : "clientPicker.noMatch.title",
                    message: query.isEmpty ? "clientPicker.empty.message" : "clientPicker.noMatch.message"
                )
                Button { addsClient = true } label: {
                    Label { Text("newAppointment.client.new") } icon: { Image(icon: .plus) }
                }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("clientPicker.newClientButton")
            }
            .padding(.horizontal, Spacing.gutter)
            .frame(maxHeight: .infinity)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("clientPicker.empty")
        } else {
            List {
                Button { addsClient = true } label: { AddRowLabel(title: "newAppointment.client.new") }
                    .listRowBackground(Palette.surface)
                    .accessibilityIdentifier("clientPicker.newClientButton")
                ForEach(clients) { client in
                    Button { pick(client) } label: { row(client) }
                        .listRowBackground(Palette.surface)
                        .accessibilityIdentifier("clientPicker.client.\(client.id.uuidString)")
                }
            }
            .scrollContentBackground(.hidden)
            .accessibilityIdentifier("clientPicker.list")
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
        HStack(spacing: Spacing.row) {
            Avatar(name: client.name, id: client.id.uuidString, size: 36)
            Text(verbatim: client.name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            Spacer(minLength: Spacing.sm)
        }
        .frame(minHeight: Spacing.touchTarget)
        .contentShape(Rectangle())
    }

    private func pick(_ client: Client) {
        dismiss()
        onPick(client)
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
            pick(client)
        }
    }
}
