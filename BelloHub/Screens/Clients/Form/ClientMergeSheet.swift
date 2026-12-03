//
//  ClientMergeSheet.swift
//  BelloHub
//

import SwiftUI

/// "Merge with a duplicate" (4.3), a sheet: pick the other profile of the same person and confirm. Her records, photos
/// and notes move to the client being edited and the other profile disappears; it cannot be undone, so it asks first.
struct ClientMergeSheet: View {
    let onMerged: () -> Void

    @State private var viewModel: ClientMergeViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(FormLinkService.self) private var formLinks: FormLinkService?
    @Environment(FormResponseService.self) private var formResponses: FormResponseService?

    init(
        keptID: UUID, vault: VaultService, profile: ProfileService, toasts: ToastService? = nil,
        onMerged: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: ClientMergeViewModel(
            keptID: keptID, vault: vault, profile: profile, toasts: toasts
        ))
        self.onMerged = onMerged
    }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                // Two different values for one field: she chooses before merging (CLI-03).
                .navigationDestination(isPresented: resolvingShown) { ClientMergeConflictsView(viewModel: viewModel) }
                .navigationTitle(Text("clientMerge.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .cancel) { dismiss() }
                            .accessibilityIdentifier("clientMerge.cancelButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        // A failed merge is said here, over the step she is on (the alert used to hang under the pushed conflicts).
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .task { await viewModel.load() }
        .alert(Text("clientForm.error.title"), isPresented: errorShown) {
            Button(role: .cancel) { viewModel.dismissError() } label: { Text("common.close") }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onChange(of: viewModel.didMerge) { _, merged in
            guard merged else { return }
            // The other profile's links and answers are this client's now.
            formLinks?.reload()
            formResponses?.reload()
            onMerged()
        }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("clientMerge.loading")
        } else if viewModel.hasNoCandidates {
            EmptyState(
                icon: .clients, title: Text("clientMerge.empty.title"), message: Text("clientMerge.empty.message")
            )
            .accessibilityIdentifier("clientMerge.empty")
            .centeredOnScreen()
        } else if viewModel.kept == nil {
            EmptyState(
                icon: .alert, title: Text("clientProfile.error.title"), message: Text(viewModel.errorMessage ?? ""),
                actions: [
                    .primary(Text("clientProfile.error.retry"), id: "clientMerge.retryButton") {
                        Task { await viewModel.load() }
                    }
                ]
            )
            .accessibilityIdentifier("clientMerge.error")
            .centeredOnScreen()
        } else {
            list
        }
    }

    private var list: some View {
        List {
            Section {
                ForEach(viewModel.results) { client in
                    Button { viewModel.chosen = client } label: { row(client) }
                        .listRowBackground(Palette.surface)
                        .accessibilityIdentifier("clientMerge.row.\(client.id.uuidString)")
                        .confirmationRow(client.id)
                }
            } header: {
                Text(intro)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .textCase(nil)
                    .padding(.bottom, Spacing.sm)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        // Every row can pick, so the question opens from the row she picked.
        .anchoredConfirmation(confirmTitle, item: plainChoice, anchor: .row) { other in
            Button(role: .destructive) { viewModel.merge(other) } label: { Text("clientMerge.confirm") }
                .accessibilityIdentifier("clientMerge.confirmButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        } message: { other in
            Text(confirmMessage(other))
        }
        .searchable(text: $viewModel.searchText, prompt: Text("clientMerge.search"))
        .accessibilityIdentifier("clientMerge.list")
    }

    private func row(_ client: Client) -> some View {
        HStack(spacing: Spacing.row) {
            PhotoAvatar(name: client.name, ownerID: client.id, size: 44).fixedAvatarText()
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: client.name)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                if client.isArchived {
                    Text("clientMerge.archived").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: Spacing.touchTarget)
        .contentShape(Rectangle())
    }

    // MARK: - Words

    private var intro: LocalizedStringResource {
        let kept = viewModel.kept
        let name = BidiIsolate.wrap(kept?.name ?? "")
        return LocalizedStringResource(
            "clientMerge.pickIntro", defaultValue: "Choose the profile to merge into \(name)."
        ).localized(in: locale)
    }

    private var confirmTitle: Text {
        Text("clientMerge.confirmTitle")
    }

    private func confirmMessage(_ other: Client) -> LocalizedStringResource {
        let from = BidiIsolate.wrap(other.name)
        let into = BidiIsolate.wrap(viewModel.kept?.name ?? "")
        return LocalizedStringResource(
            "clientMerge.confirmMessage",
            defaultValue: """
            Records, photos and notes of \(from) move to \(into). That profile is removed. \
            This cannot be undone.
            """
        ).localized(in: locale)
    }

    /// The profile she picked, for the plain confirmation: nothing to choose between the two profiles.
    private var plainChoice: Binding<Client?> {
        Binding(
            get: { viewModel.conflicts.isEmpty ? viewModel.chosen : nil },
            set: { if $0 == nil { viewModel.chosen = nil } }
        )
    }

    private var resolvingShown: Binding<Bool> {
        Binding(
            get: { viewModel.chosen != nil && !viewModel.conflicts.isEmpty },
            set: { if !$0 { viewModel.chosen = nil } }
        )
    }

    /// A merge that failed. A failed load has its own state, so only a loaded sheet raises the alert.
    private var errorShown: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil && viewModel.kept != nil },
            set: { if !$0 { viewModel.dismissError() } }
        )
    }
}

#if DEBUG
#Preview {
    ClientsPreviewHost { world in
        ClientMergeSheet(keptID: world.seeded.ana, vault: world.vault, profile: world.profile, onMerged: {})
    }
}
#endif
