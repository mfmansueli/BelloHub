//
//  PrivacyContentView.swift
//  BelloHub
//

import SwiftUI

/// Privacy and security on the mist (MR-F3, D325): the lock and its timing first; then "Devices and key" (K15, her
/// devices and the recovery key, multi-device W6); where her data is, as plain facts (this iPhone and her iCloud, how
/// the app is locked, what Bello Hub's servers keep); the names in her calendar as a link row to their home, iPhone
/// Calendar (R11); her clients' data (export all, one client's data); Advanced (`PrivacyAdvancedSection`) and the legal
/// texts, whose home this is.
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
                lockSection
                // K15 (devices-and-keys canvas, W6): "Devices and key", right after the lock.
                DevicesSection()
                whereData
                namesInCalendar
                clientData
                PrivacyAdvancedSection(publishing: publishing, showsReplace: inboxKeyID != nil)
                legal
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .screenMist()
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

    /// Facts, not settings: plain sentences with no icon or arrow (MR-F3). The server line names everything Bello Hub
    /// keeps (docs/06 sections 1 and 3, checked for the owner's line of 2026-12-10).
    private var whereData: some View {
        SettingsSection(title: "privacy.where.header") {
            VStack(alignment: .leading, spacing: Spacing.row) {
                fact(Text(verbatim: deviceFact), identifier: "privacy.icloudRow")
                fact(Text("privacy.where.serversFact"), identifier: "privacy.where.servers")
                fact(Text("privacy.where.sealedFact"), identifier: "privacy.where.sealed")
                fact(Text("privacy.where.photosFact"), identifier: "privacy.where.photos")
                if let inboxKeyID {
                    fact(Text(spoken: inboxKeyLine(inboxKeyID), locale: locale), identifier: "privacy.inboxKeyRow")
                }
            }
        }
    }

    private func fact(_ text: Text, identifier: String) -> some View {
        text.font(Typography.body).foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier(identifier)
    }

    /// "On this iPhone and in your iCloud. Locked with Face ID. Up to date."
    private var deviceFact: String {
        let status = iCloud?.status ?? .localOnly
        let keys = PrivacyWhereFacts.deviceKeys(
            syncOn: status != .localOnly, lockOn: viewModel.lockEnabled, biometry: viewModel.biometryKind
        )
        let lines = keys.map { LocalizedStringResource(String.LocalizationValue($0)).resolved(in: locale) }
        let sync = status == .localOnly ? [] : [Self.sentence(String(localized: iCloudLine))]
        return (lines + sync).joined(separator: " ")
    }

    /// The sync line is a row subtitle elsewhere ("Up to date"); among sentences it ends like one.
    private static func sentence(_ line: String) -> String {
        guard let last = line.last, !".!?。।؟…".contains(last) else { return line }
        return line + "."
    }

    /// "Names in the calendar · Hidden · in iPhone Calendar": the setting lives there (R11).
    private var namesInCalendar: some View {
        NavigationLink(value: MoreRoute.iPhoneCalendar) {
            LinkedSettingRow(
                icon: .calendar, area: .agenda, title: Text("notificationSettings.link.names"),
                value: Text(
                    spoken: viewModel.hidesNames ? LocalizedStringResource("notificationSettings.link.namesHidden")
                        : LocalizedStringResource("notificationSettings.link.namesShown"),
                    locale: locale
                )
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("privacy.namesRow")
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
                        SettingsRow(
                            icon: .user, area: .clients, title: Text("privacy.row.oneClient"), showsChevron: true
                        )
                    }
                    .buttonStyle(.belloRow)
                    .disabled(navigation == nil)
                    .accessibilityIdentifier("privacy.perClientRow")
                }
                Text("privacy.retention.subtitle").font(Typography.footnote).foregroundStyle(Palette.ink2)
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
