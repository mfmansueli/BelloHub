//
//  AccountContentView.swift
//  BelloHub
//

import SwiftUI

/// Her profile (name, business name, phone, profession, region and booking link), Language and region, sign-out and
/// the delete-account flow. Her photo is the circle at the top (`EditablePhotoAvatar`); while the booking page settings
/// show it ("Show my photo on my booking page", D109) one line under the circle says it is on her booking page too.
struct AccountContentView: View {
    @State private var viewModel: AccountViewModel
    @State private var confirmsSignOut = false

    @Environment(\.locale) private var locale
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(BookingSyncService.self) private var bookingSync: BookingSyncService?
    @Environment(SessionService.self) private var session: SessionService?
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?

    init(
        profile: ProfileService, account: AccountService, session: SessionService, toasts: ToastService? = nil,
        onSignOut: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: AccountViewModel(
            profile: profile, account: account, session: session, toasts: toasts, signOut: onSignOut
        ))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                header
                photoOnPageNote
                notices
                profileSection
                factsSection
                preferencesSection
                sessionSection
                #if DEBUG
                SetupPreviewRow()
                #endif
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
        .navigationTitle(Text("account.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm, action: viewModel.save)
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("account.saveButton")
                    .keyboardShortcut(.defaultAction)
            }
        }
        .belloSheet(isPresented: deletionSheetBinding) {
            DeleteAccountSheet(viewModel: viewModel)
        }
    }

    // MARK: - Sections

    private var header: some View {
        // Her photo, changed with a tap on the circle as everywhere else (`EditablePhotoAvatar`).
        EditablePhotoAvatar(
            name: viewModel.displayName, ownerID: viewModel.stored?.id, size: 88, identifier: "account.photo",
            prefersFrontCamera: true
        )
        .frame(maxWidth: .infinity)
    }

    /// Only while the page shows her photo, once her booking settings were read (D109), and only when there is a
    /// photo: without one the page shows her initials, so "this photo also shows" would point at nothing.
    @ViewBuilder
    private var photoOnPageNote: some View {
        if bookingSetup.hasLoaded, bookingSetup.setup.page.showsPhoto,
           let id = viewModel.stored?.id, photos?.hasPhoto(id) == true {
            FooterNote(text: "account.photo.onPage", icon: .globe)
                .accessibilityIdentifier("account.photoOnPageNote")
        }
    }

    @ViewBuilder
    private var notices: some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message).accessibilityIdentifier("account.error")
        }
        if viewModel.saved {
            InlineNotice(style: .info, title: "account.saved")
                .accessibilityIdentifier("account.savedNotice")
                .task {
                    try? await Task.sleep(for: .seconds(3))
                    viewModel.dismissSaved()
                }
        }
    }

    private var profileSection: some View {
        SettingsSection(title: "account.section.profile") {
            VStack(spacing: Spacing.row) {
                BelloTextField(
                    title: "account.field.name", text: $viewModel.displayName,
                    errorMessage: nameError(viewModel.nameIssue), identifier: "account.nameField"
                )
                BelloTextField(
                    title: "account.field.businessName", text: $viewModel.businessName,
                    prompt: "account.field.businessName.prompt",
                    errorMessage: nameError(viewModel.businessNameIssue), identifier: "account.businessNameField"
                )
            }
        }
    }

    /// Her phone (sign-in; none with Apple) and the booking link, which she cannot change here, and her profession,
    /// which opens the same cards as the setup (D115).
    private var factsSection: some View {
        SettingsSection(title: "account.section.details") {
            ListCard(dividerInset: Spacing.md) {
                if viewModel.showsSignInPhone {
                    factRow("account.field.phone", value: phoneText, identifier: "account.phoneRow")
                }
                professionRow
                bookingLinkRow
            }
        }
    }

    private var preferencesSection: some View {
        SettingsSection(title: "account.section.preferences") {
            ListCard(dividerInset: 72) {
                NavigationLink(value: MoreRoute.languageRegion) {
                    SettingsRow(
                        icon: .globe, tint: .sage, title: Text("account.row.languageRegion"),
                        subtitle: Text(spoken: regionText, locale: locale), showsChevron: true
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("account.languageRegionRow")
            }
        }
    }

    private var sessionSection: some View {
        SettingsSection(title: "account.section.session") {
            ListCard(dividerInset: 72) {
                Button { confirmsSignOut = true } label: {
                    SettingsRow(
                        icon: .logout, tint: .neutral, title: Text("more.signOut"),
                        subtitle: Text("account.signOut.subtitle")
                    )
                }
                .accessibilityIdentifier("account.signOutButton")
                .anchoredConfirmation(Text("more.signOut.confirmTitle"), isPresented: $confirmsSignOut) {
                    Button(role: .destructive, action: viewModel.confirmSignOut) { Text("more.signOut.confirm") }
                        .accessibilityIdentifier("account.signOutConfirmButton")
                    Button(role: .cancel) {} label: { Text("common.cancel") }
                } message: {
                    // TS-06 (E16): the changes sign-out would delete are counted here; the words are
                    // `SignOutWarning`'s.
                    Text(verbatim: SignOutWarning.message(
                        String(interface: LocalizedStringResource("more.signOut.confirmMessage")),
                        unsentChanges: session?.user.map { bookingSync?.unsentChangeCount(userID: $0.id) ?? 0 } ?? 0
                    ))
                }
                Button { viewModel.send(.tappedDelete) } label: {
                    SettingsRow(
                        icon: .trash, tint: .rose, title: Text("account.delete"),
                        subtitle: Text("account.delete.subtitle")
                    )
                }
                .accessibilityIdentifier("account.deleteButton")
            }
        }
    }

    // MARK: - Parts

    private var professionRow: some View {
        NavigationLink(value: MoreRoute.profession) {
            HStack(spacing: Spacing.row) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("account.field.profession").font(Typography.meta).foregroundStyle(Palette.ink2)
                    Text(verbatim: professionText.isEmpty ? "—" : professionText)
                        .font(Typography.body).foregroundStyle(Palette.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(icon: .forward).foregroundStyle(Palette.ink3).accessibilityHidden(true)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("account.professionRow")
    }

    private func factRow(_ title: LocalizedStringKey, value: String, identifier: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(title).font(Typography.meta).foregroundStyle(Palette.ink2)
            Text(verbatim: value.isEmpty ? "—" : value).font(Typography.body).foregroundStyle(Palette.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    /// Her booking link. Pressing and holding it offers Copy, the iOS way to copy a line of text; the row says
    /// "Copied" for a moment and the haptic confirms it.
    private var bookingLinkRow: some View {
        let link = bookingSetup.setup.slug.map { BookingLink(slug: $0) }
        return factRow(
            "account.field.bookingLink", value: viewModel.copiedLink ? copiedText : bookingLinkText,
            identifier: "account.bookingLinkRow"
        )
        .contentShape(.rect)
        .contextMenu {
            if let link {
                Button { viewModel.copyBookingLink(link) } label: {
                    Label { Text("bookingSettings.link.copy") } icon: { Image(icon: .link) }
                }
                .accessibilityIdentifier("account.bookingLinkCopyButton")
            }
        }
        .sensoryFeedback(.success, trigger: viewModel.copiedLink) { _, copied in copied }
        .accessibilityAction(named: Text("bookingSettings.link.copy")) {
            if let link { viewModel.copyBookingLink(link) }
        }
    }

    private var copiedText: String {
        String(localized: LocalizedStringResource("bookingSettings.link.copied").localized(in: locale))
    }

    private func nameError(_ issue: AccountRules.NameIssue?) -> LocalizedStringKey? {
        switch issue {
        case .empty: "account.error.nameEmpty"
        case .tooLong: "account.error.nameTooLong"
        case nil: nil
        }
    }

    private var deletionSheetBinding: Binding<Bool> {
        Binding(
            get: { viewModel.deletion != .idle },
            set: { presented in if !presented { viewModel.send(.cancelled) } }
        )
    }

    private var phoneText: String {
        guard let phone = viewModel.phoneE164, let catalog = try? RegionCatalog.loadBundled() else {
            return viewModel.phoneE164 ?? ""
        }
        return PhoneFormatter(catalog: catalog).international(phone)
    }

    private var professionText: String {
        guard let current = viewModel.stored else { return "" }
        let localization = AppLocalization(resolving: locale)
        let catalog = try? ProfessionCatalog.loadBundled(localization: localization)
        return current.professions.compactMap { catalog?.entry(for: $0)?.name }.joined(separator: " · ")
    }

    private var bookingLinkText: String {
        bookingSetup.setup.slug.map { BookingLink(slug: $0).display } ?? ""
    }

    private var regionText: String {
        guard let current = viewModel.stored else { return "" }
        let region = locale.localizedString(forRegionCode: current.regionCode) ?? current.regionCode
        let language = AppLocalization(rawValue: current.appLocaleID)?.nativeName ?? current.appLocaleID
        return "\(region) · \(language)"
    }
}
