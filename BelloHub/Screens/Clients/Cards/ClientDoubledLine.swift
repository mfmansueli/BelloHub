//
//  ClientDoubledLine.swift
//  BelloHub
//

import SwiftUI

/// D208: "On your list twice: Ana Costa", the quiet line over Clients (notice level 2, D126) while a client is there
/// twice. It asks first, with the words and buttons of "Same service twice" (`DuplicateMergeLine`, D211); Merge
/// opens "Merge with a duplicate" on the client she has had longest, where the copy is listed first and she chooses
/// what to keep (`ClientMergeSheet`, CLI-03). Keep both stops asking about these copies.
struct ClientDoubledLine: View {
    let group: DuplicateGroup<Client>
    let onKeep: () -> Void

    @State private var showsMerge = false
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(FormLinkService.self) private var formLinks: FormLinkService?
    @Environment(FormResponseService.self) private var formResponses: FormResponseService?
    @Environment(\.locale) private var locale

    var body: some View {
        DuplicateMergeLine(
            line: Text(
                spoken: LocalizedStringResource(
                    "clients.doubled.line", defaultValue: "On your list twice: \(BidiIsolate.wrap(group.kept.name))"
                ),
                locale: locale
            ),
            message: Text("clients.doubled.message"), identifier: "clients.doubled",
            onMerge: { showsMerge = true }, onKeep: onKeep
        )
        .padding(.horizontal, Spacing.gutter)
        .belloSheet(isPresented: $showsMerge) {
            ClientMergeSheet(
                keptID: group.kept.id, vault: vault, profile: profile, toasts: toasts, formLinks: formLinks,
                formResponses: formResponses
            ) {
                showsMerge = false
            }
        }
    }
}
