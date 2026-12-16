//
//  CredentialsContentView.swift
//  BelloHub
//

import SwiftUI

/// Training and certificates, opened from the booking page (MR-T1, D287): the switch that shows them on her page with
/// the live line of what clients read there (the preview sheet went), the list of courses and certificates (tap to
/// change, swipe to delete), "Add" in the corner and her professional registration number. A native `List`, for the
/// same reasons as the other lists of the business section.
struct CredentialsContentView: View {
    @State private var viewModel: CredentialsViewModel
    @State private var editor: CredentialEditorMode?
    @State private var pendingDeletion: Credential?
    @FocusState private var isRegistrationFocused: Bool
    @Environment(\.locale) private var locale

    init(repository: (any CatalogRepository)?, profile: ProfileService, locale: Locale, toasts: ToastService? = nil) {
        let zone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        _viewModel = State(initialValue: CredentialsViewModel(
            repository: repository, locale: locale, timeZone: zone, toasts: toasts
        ))
    }

    var body: some View {
        List {
            Section {
                ScreenIntro("credentials.subtitle")
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 0, leading: Spacing.sm, bottom: Spacing.sm, trailing: Spacing.sm))
            }
            notices
            Section {
                pageSwitch
                if let line = viewModel.pageLine {
                    LiveResultLine(
                        text: Text(spoken: LocalizedStringResource(
                            "credentials.live", defaultValue: "Clients see: “Training · \(line)”"
                        ), locale: locale),
                        identifier: "credentials.live"
                    )
                    .listRowBackground(Palette.surface)
                    .listRowInsets(EdgeInsets())
                }
            }
            credentialsSection
            registrationSection
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .screenMist()
        .toolbar {
            if viewModel.hasLoaded {
                ToolbarItem(placement: .topBarTrailing) {
                    AddMenu.single(identifier: "credentials.addButton") { editor = .add }
                }
            }
        }
        .navigationTitle(Text("credentials.title"))
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await viewModel.loadAsync() }
        .task { await viewModel.loadAsync() }
        .onChange(of: isRegistrationFocused) { _, isFocused in
            if !isFocused { viewModel.commitRegistration() }
        }
        .onDisappear { viewModel.commitRegistration() }
        .belloSheet(item: $editor) { mode in
            CredentialEditorSheet(mode: mode, viewModel: viewModel)
        }
        .deletionDialog(
            $pendingDeletion,
            anchor: .row,
            title: { credential in
                Text(spoken: LocalizedStringResource(
                    "credentials.delete.title", defaultValue: "Delete “\(credential.title)”?"
                ), locale: locale)
            },
            message: { _ in Text("credentials.delete.message") },
            confirm: DeletionConfirm(
                title: "credentials.delete.confirm", identifier: "credentials.deleteConfirmButton"
            ),
            onConfirm: { credential in Task { await viewModel.delete(credential) } }
        )
    }

    // MARK: - Notices

    /// One slot, the most serious first (D125): the others fold into the stack's "N notices" line.
    @ViewBuilder
    private var notices: some View {
        let ordered = CredentialsNotices.ordered(
            hasSaveError: viewModel.saveErrorMessage != nil, hasLoadError: viewModel.errorMessage != nil,
            leavesCredentialsOut: viewModel.leavesCredentialsOut
        )
        if !ordered.isEmpty {
            Section {
                NoticeStack(notices: ordered, identifier: "credentials.notices") { notice in
                    noticeRow(notice)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
        }
    }

    @ViewBuilder
    private func noticeRow(_ notice: CredentialsNotice) -> some View {
        switch notice {
        case .saveError:
            if let message = viewModel.saveErrorMessage {
                ErrorNotice(message: message, actionTitle: "credentials.dismiss", action: viewModel.dismissSaveError)
                    .accessibilityIdentifier("credentials.saveError")
            }
        case .loadError:
            if let message = viewModel.errorMessage {
                ErrorNotice(message: message, actionTitle: "credentials.retry", action: viewModel.load)
                    .accessibilityIdentifier("credentials.error")
            }
        case .pageLimit:
            StatusLine(
                text: Text(spoken: LocalizedStringResource(
                    "credentials.limitNotice",
                    defaultValue: """
                    Your booking page shows only the first \(PublishPayloads.credentialsLimit) \
                    credentials in this list.
                    """
                ), locale: locale),
                icon: .info
            )
            .accessibilityIdentifier("credentials.limitNotice")
        }
    }

    // MARK: - Page switch

    private var pageSwitch: some View {
        ToggleRow(
            title: LocalizedStringResource("credentials.show.title").resolved(in: locale),
            subtitle: (viewModel.showsOnPage
                ? LocalizedStringResource("credentials.show.on") : LocalizedStringResource("credentials.show.off"))
                .resolved(in: locale),
            isOn: Binding(get: { viewModel.showsOnPage }, set: { viewModel.setShowsOnPage($0) }),
            identifier: "credentials.showToggle", tile: IconTile(icon: .globe, area: .rest), insetsContent: false
        )
        .frame(minHeight: 64)
        .listRowBackground(Palette.surface)
    }

    // MARK: - Credentials

    private var credentialsSection: some View {
        Section {
            if viewModel.showsSkeleton {
                ForEach(0..<2, id: \.self) { _ in Skeleton(height: 56).listRowBackground(Palette.surface) }
            }
            if viewModel.showsEmptyState {
                EmptyState(
                    icon: .star, title: "credentials.empty.title", message: "credentials.empty.message",
                    actions: [.primary(Text("credentials.add"), id: "credentials.emptyAdd") { editor = .add }]
                )
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                .accessibilityIdentifier("credentials.empty")
            }
            ForEach(viewModel.trainings) { credential in
                Button { editor = .edit(credential) } label: {
                    CredentialRow(credential: credential, details: viewModel.details(of: credential))
                }
                .buttonStyle(.belloRow)
                .listRowBackground(Palette.surface)
                .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
                // D363: Edit and Delete on the swipe, their twins in the long-press menu (AX-M).
                .swipeRowActions(actions(for: credential))
                .accessibilityIdentifier("credentials.row.\(credential.id.uuidString)")
                .confirmationRow(credential.id)
                .accessibilityHint(Text("credentials.row.hint"))
            }
        } header: {
            if !viewModel.trainings.isEmpty { SectionHeader("credentials.section.yours", placement: .inline) }
        }
    }

    private func actions(for credential: Credential) -> SwipeRowActions {
        SwipeRowActions(
            edit: .init(identifier: "credentials.editAction.\(credential.id.uuidString)") {
                editor = .edit(credential)
            },
            delete: .init(
                title: Text("credentials.delete.action"),
                identifier: "credentials.deleteAction.\(credential.id.uuidString)"
            ) { pendingDeletion = credential }
        )
    }

    // MARK: - Registration

    private var registrationSection: some View {
        Section {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("credentials.registration.title").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text("credentials.registration.hint").font(Typography.meta).foregroundStyle(Palette.ink2)
                TextField(
                    text: $viewModel.registrationText, prompt: .prompt("credentials.registration.prompt")
                ) { Text("credentials.registration.title") }
                    .font(Typography.body)
                    .foregroundStyle(viewModel.isRegistrationValid ? Palette.ink : Palette.coralText)
                    .focused($isRegistrationFocused)
                    .submitLabel(.done)
                    .onSubmit { isRegistrationFocused = false }
                    .padding(.horizontal, Spacing.md)
                    .frame(minHeight: 52)
                    .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                    .fieldBorder(focused: isRegistrationFocused, error: !viewModel.isRegistrationValid)
                    .accessibilityIdentifier("credentials.registrationField")
                if !viewModel.isRegistrationValid {
                    Text("credentials.registration.tooLong")
                        .font(Typography.footnote).foregroundStyle(Palette.coralText)
                        .accessibilityAddTraits(.updatesFrequently)
                }
            }
            .padding(.vertical, Spacing.row)
            .listRowBackground(Palette.surface)
        } header: {
            SectionHeader("credentials.section.registration", placement: .inline)
        }
    }

}
