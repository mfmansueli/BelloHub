//
//  ClientModeWhoSheet.swift
//  BelloHub
//

import SwiftUI

/// "Fill in here" from a form's or consent's detail (F6, D240), or from the health form's (A19-detalhe): "Who is it
/// for?", then client mode opens at once for the client she picked. The health form opens through the same door as
/// "Update here" (`ClientModeHealthStart`), with that client's last answers in place. The sheet goes once she hands
/// back.
struct ClientModeWhoSheet: View {
    /// What she hands over: one of her forms or consents, or her health form (free, D163).
    enum Handing {
        case form(CustomForm)
        case health
    }

    let handing: Handing
    @State private var request: ClientModeRequest?
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ClientPickerList(onPick: pick)
                .safeAreaInset(edge: .bottom) {
                    StatusLine(text: Text("clientMode.who.note"), icon: .info)
                        .padding(.horizontal, Spacing.gutter)
                        .padding(.vertical, Spacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Palette.bg)
                        .accessibilityIdentifier("clientMode.who.note")
                }
                .navigationTitle(Text("formSend.who.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("clientMode.who.close")
                    }
                }
        }
        .clientMode($request) { _ in dismiss() }
    }

    private func pick(_ client: Client) {
        switch handing {
        case .form(let form):
            request = ClientModeRequest(clientID: client.id, clientName: client.name, form: form)
        case .health:
            guard let vault, let links else { return }
            Task {
                request = await ClientModeHealthStart.request(
                    clientID: client.id, clientName: client.name,
                    source: HealthUpdateSource(vault: vault, links: links),
                    professions: profile?.profile?.professions ?? [], locale: locale
                )
            }
        }
    }
}
