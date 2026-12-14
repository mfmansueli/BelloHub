//
//  ClientEditView.swift
//  BelloHub
//

import SwiftUI

/// 4.3 ClientEdit. Name, WhatsApp, email, birthday and tags; stopping online booking with a private reason; turning
/// reminders off; archiving (the client leaves the lists, the record stays, and she can be restored) and merging a
/// duplicate profile into this one; exporting her record (4.10) and deleting her data when she asks
/// (`ClientDeleteDataRow`, D30): Export, Merge, Archive and Delete data are the rows of one card (CV-CL4), the two
/// answers to a data-subject request at its ends. The birthday is one row that opens in place (`BirthdayField`).
///
/// It is pushed from the record (CV-CL4, D271): Back until she changes something, then Cancel, which asks before it
/// drops a change, and Save lit in the corner (`editorToolbar`).
struct ClientEditView: View {
    let onFinish: (ClientFormViewModel.Finish) -> Void
    let onOpenExisting: (UUID) -> Void
    /// The duplicate was merged into this client: the screen has nothing left to edit.
    let onMerged: () -> Void
    /// Her data was deleted: there is no profile to go back to.
    let onDeleted: () -> Void

    @State private var viewModel: ClientFormViewModel
    @State private var confirmsArchive = false
    @State private var showsMerge = false
    @State private var recordSheet: RecordSheet?
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile
    @Environment(FormLinkService.self) private var formLinks: FormLinkService?
    @Environment(FormResponseService.self) private var formResponses: FormResponseService?
    private let vault: VaultService
    private let toasts: ToastService?
    private let clientID: UUID

    /// - Parameters:
    ///   - toasts: the app's toast service, read from the environment by the screen that pushes this one.
    ///   - outbound: the booking server's queue, so a saved online-booking switch says whether it went out.
    init(
        clientID: UUID, vault: VaultService, profile: ProfileService, registrar: any ClientRegistering,
        toasts: ToastService? = nil, outbound: OutboundQueue? = nil,
        onFinish: @escaping (ClientFormViewModel.Finish) -> Void,
        onOpenExisting: @escaping (UUID) -> Void, onMerged: @escaping () -> Void,
        onDeleted: @escaping () -> Void = {}
    ) {
        var networkWaits: (@MainActor () -> Bool)?
        if let outbound {
            networkWaits = { outbound.waitsForNetwork }
        }
        _viewModel = State(initialValue: ClientFormViewModel(
            mode: .edit(clientID: clientID), registrar: registrar, vault: vault, profile: profile,
            toasts: toasts, networkWaits: networkWaits
        ))
        self.toasts = toasts
        self.vault = vault
        self.clientID = clientID
        self.onFinish = onFinish
        self.onOpenExisting = onOpenExisting
        self.onMerged = onMerged
        self.onDeleted = onDeleted
    }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text(verbatim: title))
            .navigationBarTitleDisplayMode(.inline)
            // Why: a form that ends with Cancel or Save is a task of its own; the tab bar would cover its last rows.
            .toolbarVisibility(.hidden, for: .tabBar)
            .editorToolbar(
                hasChanges: viewModel.isDirty, canSave: viewModel.canSave, isSaving: viewModel.isSaving,
                presentation: .pushed, idPrefix: "clientEdit", onSave: viewModel.save
            )
            // The success haptic of a save comes with its toast (ClientFormFeedback), so none is played here.
            .task { await viewModel.load() }
            .belloSheet(isPresented: $showsMerge) {
                ClientMergeSheet(
                    keptID: clientID, vault: vault, profile: profile, toasts: toasts, formLinks: formLinks,
                    formResponses: formResponses
                ) {
                    showsMerge = false
                    onMerged()
                }
            }
            .recordSheet(item: $recordSheet)
            // CV-CL3: a failed save keeps the form and what she typed, one notice with Try again.
            .failureNotice(viewModel.original == nil ? nil : viewModel.errorMessage, identifier: "clientEdit.failure") {
                viewModel.save()
            }
            .onChange(of: viewModel.finish) { _, finish in
                if let finish { onFinish(finish) }
            }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.original != nil {
            form
        } else if viewModel.isMissing {
            EmptyState(
                icon: .user, title: Text("clientProfile.missing.title"), message: Text("clientProfile.missing.message")
            )
            .accessibilityIdentifier("clientEdit.missing")
            .centeredOnScreen()
        } else if viewModel.errorMessage != nil {
            EmptyState(
                icon: .alert, title: Text("clientProfile.error.title"), message: Text(viewModel.errorMessage ?? ""),
                actions: [
                    .primary(Text("clientProfile.error.retry"), id: "clientEdit.retryButton") {
                        Task { await viewModel.load() }
                    }
                ]
            )
            .accessibilityIdentifier("clientEdit.error")
            .centeredOnScreen()
        } else {
            VStack(spacing: Spacing.md) {
                Skeleton(height: 52)
                Skeleton(height: 52)
                Skeleton(height: 52)
                Spacer(minLength: 0)
            }
            .padding(Spacing.gutter)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("clientProfile.loading"))
            .accessibilityIdentifier("clientEdit.loading")
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                EditablePhotoAvatar(
                    name: viewModel.draft.name, ownerID: clientID, size: 80, identifier: "clientEdit.photo"
                )
                    .fixedAvatarText()
                    .frame(maxWidth: .infinity)
                ClientFormFields(viewModel: viewModel, idPrefix: "clientEdit", onOpenExisting: onOpenExisting)
                ListCard {
                    BirthdayField(
                        birthday: Binding(get: { viewModel.draft.birthday }, set: { viewModel.draft.birthday = $0 }),
                        problem: viewModel.birthdayProblem, currentYear: viewModel.currentYear, formatters: formatters
                    )
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.xs)
                }
                .revealed(as: .birthday, by: viewModel)
                ClientTagPicker(
                    tags: viewModel.tags, selected: viewModel.draft.tagIDs, idPrefix: "clientEdit",
                    onToggle: viewModel.toggleTag, onCreate: createTag, onDeleted: viewModel.tagDeleted
                )
                ClientEditBookingSection(viewModel: viewModel)
                actions
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .revealsFirstIssue(of: viewModel)
        .accessibilityIdentifier("clientEdit.form")
    }

    /// One card of rows (CV-CL4): Export (its home is Documents; this row opens it), Merge, Archive or Restore, and
    /// Delete data last.
    private var actions: some View {
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            ActionRow(
                icon: .share, area: .clients, title: "clientEdit.exportData.title",
                subtitle: Text("clientEdit.export.inDocuments"), standsAlone: false,
                identifier: "clientEdit.exportDataRow", action: { recordSheet = .exportRecord(clientID: clientID) }
            )
            ActionRow(
                icon: .clients, area: .clients, title: "clientEdit.merge",
                subtitle: Text("clientEdit.merge.subtitle"), standsAlone: false, identifier: "clientEdit.mergeRow",
                action: { showsMerge = true }
            )
            if viewModel.original?.isArchived == true {
                ActionRow(
                    icon: .box, area: .clients, title: Text(spoken: restoreTitle, locale: locale),
                    subtitle: Text("clientEdit.restore.subtitle"), showsChevron: false, standsAlone: false,
                    identifier: "clientEdit.restoreRow", action: { viewModel.setArchived(false) }
                )
            } else {
                ActionRow(
                    icon: .box, area: .clients, title: Text(spoken: archiveRowTitle, locale: locale),
                    subtitle: Text("clientEdit.archive.subtitle"), showsChevron: false, standsAlone: false,
                    identifier: "clientEdit.archiveRow", action: { confirmsArchive = true }
                )
                .anchoredConfirmation(archiveTitle, isPresented: $confirmsArchive) {
                    Button { viewModel.setArchived(true) } label: { Text("clientEdit.archive.confirm") }
                        .accessibilityIdentifier("clientEdit.archiveConfirmButton")
                    Button(role: .cancel) {} label: { Text("common.cancel") }
                } message: {
                    Text(archiveMessage)
                }
            }
            ClientDeleteDataRow(clientID: clientID, firstName: viewModel.firstName, standsAlone: false) { _ in
                onDeleted()
            }
        }
    }

    // MARK: - Words

    private var term: String {
        BidiIsolate.wrap(profile.clientTerm.singularText(in: locale))
    }

    /// "Edit client", with the word she chose for the people she serves.
    private var title: String {
        LocalizedStringResource("clientEdit.title", defaultValue: "Edit \(term)").barTitle(in: locale)
    }

    private var archiveRowTitle: LocalizedStringResource {
        LocalizedStringResource("clientEdit.archive.title", defaultValue: "Archive \(term)").localized(in: locale)
    }

    private var restoreTitle: LocalizedStringResource {
        LocalizedStringResource("clientEdit.restore.title", defaultValue: "Restore \(term)").localized(in: locale)
    }

    /// "Archive Ana?": her first name, so it is clear who disappears from the lists.
    private var archiveTitle: Text {
        Text(LocalizedStringResource(
            "clientEdit.archive.dialogTitle", defaultValue: "Archive \(BidiIsolate.wrap(viewModel.firstName))?"
        ).localized(in: locale))
    }

    private var archiveMessage: LocalizedStringResource {
        LocalizedStringResource(
            "clientEdit.archive.dialogMessage",
            defaultValue: """
            \(BidiIsolate.wrap(viewModel.firstName)) leaves your lists and booking suggestions. \
            The record is kept; restore it any time.
            """
        ).localized(in: locale)
    }

    private var formatters: Formatters {
        let timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    // MARK: - Actions

    private func createTag(_ name: String) {
        Task { await viewModel.addTag(named: name) }
    }
}

#if DEBUG
#Preview {
    ClientsPreviewHost { world in
        NavigationStack {
            ClientEditView(
                clientID: world.seeded.ana, vault: world.vault, profile: world.profile, registrar: world.registration,
                onFinish: { _ in }, onOpenExisting: { _ in }, onMerged: {}
            )
        }
    }
}
#endif
