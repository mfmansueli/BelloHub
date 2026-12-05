//
//  PrivacyContentView.swift
//  BelloHub
//

import SwiftUI

/// Where her data lives (this iPhone, her iCloud, the booking server), the lock and its timing, photos, lock-screen
/// names, the export, retention, Advanced (the optional backup key with no status or warning, D63, and Replace form
/// key, `PrivacyAdvancedSection`), the legal texts and the no-analytics promise.
struct PrivacyContentView: View {
    @State private var viewModel: PrivacyViewModel
    /// The key id of her booking-form key (docs/06 section 3.2): the page shows the same code in its footer, so she
    /// can check that her clients seal their forms to this iPhone's key. Nil while the vault is locked.
    private let inboxKeyID: String?
    /// For "Replace form key"; nil in previews without a booking server.
    private let publishing: PublishingService?

    @Environment(\.locale) private var locale
    /// Optional so previews without the tab router still build; the app always provides one.
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    /// "Export or delete one client's data": the client picker, then that client's Edit (PRIV-03).
    @State private var picksClient = false
    /// The data requests she answered (JOURNEY-01); optional so previews without the mailbox still build.
    @Environment(MailboxService.self) private var mailbox: MailboxService?
    /// The vault's iCloud sync (D102); optional so previews without it still build, and then read as not syncing.
    @Environment(SyncStatusService.self) private var iCloud: SyncStatusService?

    init(
        lock: AppLockService, notifications: NotificationSettingsService, localization: AppLocalization,
        inboxKeyID: String? = nil, publishing: PublishingService? = nil
    ) {
        self.inboxKeyID = inboxKeyID
        self.publishing = publishing
        _viewModel = State(initialValue: PrivacyViewModel(
            lock: lock, notifications: notifications, localization: localization
        ))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                whereData
                lockSection
                photosAndNames
                clientData
                PrivacyAdvancedSection(publishing: publishing, showsReplace: inboxKeyID != nil)
                legal
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
        .navigationTitle(Text("privacy.title"))
        .navigationBarTitleDisplayMode(.inline)
        .belloSheet(isPresented: $picksClient) {
            ClientPickerSheet { client in navigation?.openClientEdit(client.id) }
        }
        .belloSheet(isPresented: Binding(
            get: { viewModel.openedNotice != nil }, set: { if !$0 { viewModel.closeNotice() } }
        )) {
            if let notice = viewModel.openedNotice {
                LegalNoticeSheet(text: notice)
            }
        }
    }

    // MARK: - Sections

    private var whereData: some View {
        SettingsSection(title: "privacy.section.where") {
            VStack(alignment: .leading, spacing: Spacing.row) {
                whereCard
                // How the iCloud copy is protected, whatever the sync is doing (D102, docs/06 section 4).
                Text("privacy.where.icloud.note").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    private var whereCard: some View {
        ListCard(dividerInset: 72) {
            SettingsRow(icon: .phone, area: .rest, title: Text("privacy.where.phone"),
                    subtitle: Text("privacy.where.phone.subtitle"))
            SettingsRow(icon: .cloud, area: .rest, title: Text("privacy.where.icloud"),
                    subtitle: Text(iCloudLine))
                .accessibilityIdentifier("privacy.icloudRow")
            SettingsRow(icon: .globe, area: .rest, title: Text("privacy.where.servers"),
                    subtitle: Text("privacy.where.servers.subtitle"))
            SettingsRow(icon: .shield, area: .rest, title: Text("privacy.where.analytics"),
                    subtitle: Text("privacy.where.analytics.subtitle"))
            if let inboxKeyID {
                SettingsRow(icon: .lock, area: .rest, title: Text("privacy.inboxKey.title"),
                        subtitle: Text(spoken: inboxKeyLine(inboxKeyID), locale: locale))
                    .accessibilityIdentifier("privacy.inboxKeyRow")
            }
        }
    }

    /// "Up to date", "Your iCloud storage is full…": the sync as it is now (docs/13 flow 19).
    private var iCloudLine: LocalizedStringResource {
        LocalizedStringResource(String.LocalizationValue(ICloudSyncLines.privacyKey(iCloud?.status ?? .localOnly)))
            .localized(in: locale)
    }

    /// "Form key Qx9fT2mA7Hk. Your booking form shows the same code at the bottom."
    private func inboxKeyLine(_ keyID: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "privacy.inboxKey.subtitle",
            defaultValue: """
            Form key \(keyID). Your booking form shows the same code at the bottom.
            """
        ).localized(in: locale)
    }

    private var lockSection: some View {
        SettingsSection(title: "privacy.section.lock") {
            ListCard(dividerInset: Spacing.md) {
                ToggleRow(
                    title: lockTitle.resolved(in: locale), subtitle: lockSubtitle.resolved(in: locale),
                    isOn: Binding(get: { viewModel.lockEnabled }, set: viewModel.setLockEnabled),
                    identifier: "privacy.lockSwitch"
                )
                if viewModel.lockEnabled {
                    MenuPickerRow(
                        title: "privacy.lockAfter",
                        selection: Binding(get: { viewModel.graceSeconds }, set: viewModel.setGraceSeconds),
                        options: viewModel.graceOptions,
                        label: {
                            LocalizedStringResource(String.LocalizationValue(PrivacySummary.graceKey($0)))
                                .resolved(in: locale)
                        },
                        identifier: "privacy.lockAfterMenu"
                    )
                }
            }
        }
    }

    private var photosAndNames: some View {
        SettingsSection(title: "privacy.section.photosAndNames") {
            ListCard(dividerInset: 72) {
                SettingsRow(icon: .camera, area: .clients, title: Text("privacy.photos"),
                        subtitle: Text("privacy.photos.subtitle"))
                ToggleRow(
                    title: String(interface: LocalizedStringResource("privacy.hideNames")),
                    subtitle: String(interface: LocalizedStringResource("privacy.hideNames.subtitle")),
                    isOn: Binding(get: { viewModel.hideNames }, set: viewModel.setHideNames),
                    identifier: "privacy.hideNamesSwitch"
                )
            }
        }
    }

    private var clientData: some View {
        SettingsSection(title: "privacy.section.clientData") {
            VStack(alignment: .leading, spacing: Spacing.row) {
                ListCard(dividerInset: 72) {
                    NavigationLink(value: MoreRoute.exportAll) {
                        SettingsRow(icon: .download, area: .rest, title: Text("privacy.exportAll"),
                                subtitle: Text("privacy.exportAll.subtitle"), showsChevron: true)
                    }
                    .buttonStyle(.belloRow)
                    .accessibilityIdentifier("privacy.exportAllRow")
                    Button { picksClient = true } label: {
                        SettingsRow(icon: .user, area: .clients, title: Text("privacy.perClient"), showsChevron: true)
                    }
                    .buttonStyle(.belloRow)
                    .disabled(navigation == nil)
                    .accessibilityIdentifier("privacy.perClientRow")
                    SettingsRow(icon: .clock, area: .rest, title: Text("privacy.retention"),
                            subtitle: Text("privacy.retention.subtitle"))
                }
                Text("privacy.clientData.note").font(Typography.footnote).foregroundStyle(Palette.ink2)
                if let answered = mailbox?.answeredRequests, !answered.isEmpty {
                    AnsweredRequestsList(requests: answered)
                }
            }
        }
    }

    private var legal: some View {
        SettingsSection(title: "privacy.section.legal") {
            VStack(alignment: .leading, spacing: Spacing.row) {
                // Nothing is lost and she can try again: an action line, not a card (D125).
                if let message = viewModel.legalErrorMessage {
                    ActionLine(
                        text: Text(verbatim: message), tone: .attention, actionTitle: Text("toast.action.tryAgain"),
                        identifier: "privacy.legalError", action: viewModel.retryLegal
                    )
                }
                ListCard(dividerInset: 72) {
                    ForEach(LegalNotice.offered(in: viewModel.localization)) { notice in
                        Button { viewModel.open(notice) } label: {
                            SettingsRow(icon: .document, area: .rest, title: Text(notice.title), showsChevron: true)
                        }
                        .accessibilityIdentifier("privacy.legal.\(notice.rawValue)")
                    }
                }
            }
        }
    }

    // MARK: - Texts

    private var lockTitle: LocalizedStringResource {
        switch viewModel.biometryKind {
        case .faceID: "privacy.lock.faceID"
        case .touchID: "privacy.lock.touchID"
        case .opticID: "privacy.lock.opticID"
        case .passcodeOnly: "privacy.lock.passcode"
        }
    }

    private var lockSubtitle: LocalizedStringResource {
        viewModel.biometryKind == .passcodeOnly ? "privacy.lock.passcode.subtitle" : "privacy.lock.subtitle"
    }
}
