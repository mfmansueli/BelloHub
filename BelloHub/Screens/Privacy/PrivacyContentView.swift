//
//  PrivacyContentView.swift
//  BelloHub
//

import SwiftUI

/// Where her data lives (this iPhone, her iCloud, the booking server), the lock and its timing, photos, lock-screen
/// names, the export, retention, the optional backup key (an advanced item with no status or warning, D63), the legal
/// texts and the no-analytics promise.
struct PrivacyContentView: View {
    @State private var viewModel: PrivacyViewModel
    /// The key id of her booking-form key (docs/06 section 3.2): the page shows the same code in its footer, so she
    /// can check that her clients seal their forms to this iPhone's key. Nil while the vault is locked.
    private let inboxKeyID: String?

    @Environment(\.locale) private var locale
    /// Optional so previews without the tab router still build; the app always provides one.
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    /// "Export or delete one client's data": the client picker, then that client's Edit (PRIV-03).
    @State private var picksClient = false
    /// The data requests she answered (JOURNEY-01); optional so previews without the mailbox still build.
    @Environment(MailboxService.self) private var mailbox: MailboxService?

    init(
        lock: AppLockService, notifications: NotificationSettingsService, localization: AppLocalization,
        inboxKeyID: String? = nil
    ) {
        self.inboxKeyID = inboxKeyID
        _viewModel = State(initialValue: PrivacyViewModel(
            lock: lock, notifications: notifications, localization: localization
        ))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("privacy.subtitle").font(Typography.body).foregroundStyle(Palette.ink2)
                whereData
                lockSection
                photosAndNames
                clientData
                advanced
                legal
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
        .navigationTitle(Text("privacy.title"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $picksClient) {
            ClientPickerSheet { client in navigation?.openClientEdit(client.id) }
        }
        .sheet(isPresented: Binding(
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
            ListCard(dividerInset: 72) {
                MoreRow(icon: .phone, tint: .sage, title: Text("privacy.where.phone"),
                        subtitle: Text("privacy.where.phone.subtitle"))
                MoreRow(icon: .cloud, tint: .peach, title: Text("privacy.where.icloud"),
                        subtitle: Text("privacy.where.icloud.subtitle"))
                MoreRow(icon: .globe, tint: .rose, title: Text("privacy.where.servers"),
                        subtitle: Text("privacy.where.servers.subtitle"))
                MoreRow(icon: .shield, tint: .sage, title: Text("privacy.where.analytics"),
                        subtitle: Text("privacy.where.analytics.subtitle"))
                if let inboxKeyID {
                    MoreRow(icon: .lock, tint: .neutral, title: Text("privacy.inboxKey.title"),
                            subtitle: Text(inboxKeyLine(inboxKeyID)))
                        .accessibilityIdentifier("privacy.inboxKeyRow")
                }
            }
        }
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

    /// The 12 words, out of the everyday path (D63): her key is in her iCloud Keychain, so they matter only on an
    /// iPhone that cannot get it from there. No status and no warning, just what it is for.
    private var advanced: some View {
        SettingsSection(title: "privacy.section.advanced") {
            ListCard(dividerInset: 72) {
                NavigationLink(value: MoreRoute.recoveryKey) {
                    MoreRow(
                        icon: .key, tint: .neutral, title: Text("privacy.recoveryKey"),
                        subtitle: Text("privacy.recoveryKey.subtitle"), showsChevron: true
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("privacy.recoveryKeyRow")
            }
        }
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
                MoreRow(icon: .camera, tint: .peach, title: Text("privacy.photos"),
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
                        MoreRow(icon: .download, tint: .sage, title: Text("privacy.exportAll"),
                                subtitle: Text("privacy.exportAll.subtitle"), showsChevron: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("privacy.exportAllRow")
                    Button { picksClient = true } label: {
                        MoreRow(icon: .user, tint: .neutral, title: Text("privacy.perClient"),
                                subtitle: Text("privacy.perClient.subtitle"), showsChevron: true)
                    }
                    .buttonStyle(.plain)
                    .disabled(navigation == nil)
                    .accessibilityIdentifier("privacy.perClientRow")
                    MoreRow(icon: .clock, tint: .neutral, title: Text("privacy.retention"),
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
                if let message = viewModel.legalErrorMessage {
                    ErrorNotice(message: message).accessibilityIdentifier("privacy.legalError")
                }
                ListCard(dividerInset: 72) {
                    ForEach(LegalNotice.allCases) { notice in
                        Button { viewModel.open(notice) } label: {
                            MoreRow(icon: .document, tint: .neutral, title: Text(notice.title), showsChevron: true)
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
