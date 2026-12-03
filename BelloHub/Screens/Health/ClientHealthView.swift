//
//  ClientHealthView.swift
//  BelloHub
//

import SwiftUI

/// 4.5 ClientHealth: Health and consents. The entry the Clients tab pushes (`ClientsRoute.health`). It only reads the
/// Services from the environment and hands them to `ClientHealthContentView`, which owns the ViewModel: a ViewModel
/// that needs the vault cannot be made in the initializer of a view that has no parameters but the client's id.
struct ClientHealthView: View {
    let clientID: UUID
    /// The health form to show the answers of, when the record opened one (CLI-08).
    var formID: UUID?
    /// A sheet to open at once, when a pre-visit line sent her here to record it (WORK-15).
    var start: ClientHealthStart?
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(\.photoProcessing) private var photoProcessing
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.locale) private var locale

    init(clientID: UUID, formID: UUID? = nil, start: ClientHealthStart? = nil) {
        self.clientID = clientID
        self.formID = formID
        self.start = start
    }

    var body: some View {
        ClientHealthContentView(
            clientID: clientID, formID: formID, repository: vault.repository, records: vault.repository,
            profile: profile, photos: photoProcessing, locale: locale, start: start, toasts: toasts
        )
    }
}

#if DEBUG
#Preview {
    let repository = InMemoryClientRecordRepository()
    let client = Client(name: "Ana Costa", createdAt: Date())
    let vault = VaultService(repository: repository)
    return NavigationStack { ClientHealthView(clientID: client.id) }
        .environment(vault)
        .environment(ProfileService(vault: vault))
        .environment(ToastService())
        .task { _ = try? await repository.save(client) }
}
#endif
