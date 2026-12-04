//
//  HealthFormAnswerView.swift
//  BelloHub
//

import SwiftUI

/// One health form's answers (D173), pushed from the record's Documents and History, Alerts, the send sheet and a
/// form that just arrived. It reads the Services from the environment and hands them to
/// `HealthFormAnswerContentView`, which owns the ViewModel. Opening a form is looking at it, so a form that just
/// arrived leaves "To see" here, whichever way she came in.
struct HealthFormAnswerView: View {
    let clientID: UUID
    let formID: UUID
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(MailboxService.self) private var mailbox: MailboxService?
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.photoProcessing) private var photoProcessing
    @Environment(\.locale) private var locale

    var body: some View {
        HealthFormAnswerContentView(viewModel: ClientHealthViewModel(
            clientID: clientID, formID: formID, repository: vault.repository, records: vault.repository,
            profile: profile, photos: photoProcessing, locale: locale, toasts: toasts
        ))
        .task { mailbox?.markFormSeen(formID: formID) }
    }
}

#if DEBUG
#Preview {
    let repository = InMemoryClientRecordRepository()
    let client = Client(name: "Ana Costa", createdAt: Date())
    let form = HealthForm(
        id: UUID(), clientID: client.id, formVersion: 1, filledBy: .client, isForMinor: true,
        signedAt: Date().addingTimeInterval(-86_400),
        answers: ["allergies": .choices(["fragrance"]), "medication": .no], minorName: "Bia Costa"
    )
    let vault = VaultService(repository: repository)
    return NavigationStack { HealthFormAnswerView(clientID: client.id, formID: form.id) }
        .environment(vault)
        .environment(ProfileService(vault: vault))
        .environment(ToastService())
        .task {
            _ = try? await repository.save(client)
            _ = await repository.importHealthForm(form)
        }
}
#endif
