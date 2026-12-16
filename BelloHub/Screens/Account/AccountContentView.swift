//
//  AccountContentView.swift
//  BelloHub
//

import SwiftUI

/// Her account on the mist (MR-A1, D329), a pushed form: Save in the corner, dimmed until something changed, and Back
/// becomes Cancel with a change (`editorToolbar`, R2). Her photo is the large circle at the top with its menu (the
/// one place for it, M3); her name, business name and social media @ as inline label-value rows in one card (FD-35),
/// with the live line of how her page names her;
/// her profession, her booking link with Copy, and how she signs in as a fact; sign-out and the delete-account flow
/// at the end. Language and region moved to Preferences (A3). While the booking
/// page settings show it ("Show my photo on my booking page", D109) one line under the circle says it is on her booking
/// page too.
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
                pageLine
                factsSection
                signInFact
                sessionSection
                #if DEBUG
                SetupPreviewRow()
                #endif
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .screenMist()
        .navigationTitle(Text("account.title"))
        .navigationBarTitleDisplayMode(.inline)
        .editorToolbar(
            hasChanges: viewModel.hasChanges, canSave: viewModel.isValid && !viewModel.isSaving,
            presentation: .pushed, idPrefix: "account", onSave: viewModel.save
        )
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

    /// A failed save only. The "Saved." box is gone (D125): Save greys out, the haptic plays and VoiceOver hears it.
    @ViewBuilder
    private var notices: some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message).accessibilityIdentifier("account.error")
        }
    }

    /// "On your page: Maria Silva · Studio Bella, with your photo." Her page's name follows what she types.
    /// With only her name, her name alone (`AccountRules.pageLine`).
    @ViewBuilder
    private var pageLine: some View {
        let hasPhoto = viewModel.stored.map { photos?.hasPhoto($0.id) == true } ?? false
        if let line = AccountRules.pageLine(
            name: viewModel.displayName, business: viewModel.businessName, hasPhoto: hasPhoto
        ) {
            LiveResultLine(text: Text(spoken: line, locale: locale), identifier: "account.live")
        }
    }

    /// Her profession, which opens the same list as the setup (D115), and the booking link, which she cannot change
    /// here.
    private var factsSection: some View {
        SettingsSection(title: "account.section.details") {
            ListCard(dividerInset: Spacing.md) {
                professionRow
                bookingLinkRow
            }
        }
    }

    /// How she signs in, as a fact (MR-A1): her phone, or her Apple Account.
    @ViewBuilder
    private var signInFact: some View {
        if viewModel.showsSignInPhone {
            let phone = phoneText
            Text(spoken: LocalizedStringResource("account.signIn.phone", defaultValue: "You sign in with \(phone)."),
                 locale: locale)
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("account.phoneRow")
        } else if viewModel.signInMethod == .apple {
            Text("account.signIn.apple")
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("account.signInFact")
        }
    }

    /// The question, with the changes sign-out would delete when there are any (`SignOutWarning`, D365).
    private var signOutTitle: Text {
        Text(verbatim: SignOutWarning.title(
            String(interface: LocalizedStringResource("more.signOut.confirmTitle")),
            unsentChanges: session?.user.map { bookingSync?.unsentChangeCount(userID: $0.id) ?? 0 } ?? 0
        ))
    }

    private var sessionSection: some View {
        SettingsSection(title: "account.section.session") {
            ListCard(dividerInset: 72) {
                Button { confirmsSignOut = true } label: {
                    SettingsRow(
                        icon: .logout, area: .rest, title: Text("more.signOut"),
                        subtitle: Text("account.signOut.subtitle")
                    )
                }
                .accessibilityIdentifier("account.signOutButton")
                // TS-06 (E16): the changes sign-out would delete are counted in the title (D365); the words are
                // `SignOutWarning`'s.
                .anchoredConfirmation(signOutTitle, isPresented: $confirmsSignOut) {
                    Button(role: .destructive, action: viewModel.confirmSignOut) { Text("more.signOut.confirm") }
                        .accessibilityIdentifier("account.signOutConfirmButton")
                    Button(role: .cancel) {} label: { Text("common.cancel") }
                } message: {
                    Text(verbatim: String(interface: LocalizedStringResource("more.signOut.confirmMessage")))
                }
                Button { viewModel.send(.tappedDelete) } label: {
                    SettingsRow(
                        icon: .trash, area: .rest, title: Text("account.delete"),
                        subtitle: Text("account.delete.subtitle"), isDestructive: true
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
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("account.professionRow")
    }

    private func factRow(_ title: LocalizedStringKey, value: String, identifier: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(title).font(Typography.meta).foregroundStyle(Palette.ink2)
            Text(spoken: value.isEmpty ? "—" : value, locale: locale).font(Typography.body).foregroundStyle(Palette.ink)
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
        return HStack(spacing: Spacing.sm) {
            factRow(
                "account.field.bookingLink", value: viewModel.copiedLink ? copiedText : bookingLinkText,
                identifier: "account.bookingLinkRow"
            )
            // Copy in sight (MR-A1); the long press keeps it too.
            if let link {
                Button { viewModel.copyBookingLink(link) } label: {
                    Label { Text("shareLink.copy.short") } icon: { Image(icon: .copy) }
                }
                    .buttonStyle(.belloLink)
                    .accessibilityLabel(Text("bookingSettings.link.copy"))
                    .padding(.trailing, Spacing.md)
                    .accessibilityIdentifier("account.bookingLinkCopy")
            }
        }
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

    private var deletionSheetBinding: Binding<Bool> {
        Binding(
            get: { viewModel.deletion != .idle },
            set: { presented in if !presented { viewModel.send(.cancelled) } }
        )
    }

    private var phoneText: String {
        viewModel.phoneE164.map(PhoneFormatter.shown) ?? ""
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
}

// MARK: - Profile

// The profile card's three inline fields live here so the screen's body stays within the type length rule.
extension AccountContentView {
    /// Name, business and @ as label · value rows of one card, edited where they are read (MR-A1, FD-35); a field's
    /// error is one line under the card.
    private var profileSection: some View {
        SettingsSection(title: "account.section.profile") {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ListCard(dividerInset: Spacing.md) {
                    inlineField(
                        "account.field.name", text: $viewModel.displayName, prompt: nil, identifier: "account.nameField"
                    )
                    inlineField(
                        "account.field.businessName", text: $viewModel.businessName,
                        prompt: "account.field.businessName.prompt", identifier: "account.businessNameField"
                    )
                    inlineField(
                        "socialHandle.title", text: $viewModel.socialHandle, prompt: "socialHandle.prompt",
                        isSensitive: true, identifier: "account.socialHandleField"
                    )
                }
                ForEach(Array(fieldErrors.enumerated()), id: \.offset) { _, message in
                    Text(message).font(Typography.footnote).foregroundStyle(Palette.coralText)
                        .accessibilityAddTraits(.updatesFrequently)
                }
                FooterNote(text: "socialHandle.note", icon: .info)
            }
        }
    }

    /// One row: the title, and the field after it with its words at the trailing edge.
    private func inlineField(
        _ title: LocalizedStringKey, text: Binding<String>, prompt: LocalizedStringKey?, isSensitive: Bool = false,
        identifier: String
    ) -> some View {
        LabeledValueRow(label: Text(title), style: .setting, combines: false) {
            TextField(text: text, prompt: prompt.map { Text.prompt($0) }) { Text(title) }
                .multilineTextAlignment(.trailing)
                .autocorrectionDisabled(isSensitive)
                .textInputAutocapitalization(isSensitive ? .never : .words)
                .accessibilityIdentifier(identifier)
        }
    }

    /// The errors of the three fields, in their order.
    private var fieldErrors: [LocalizedStringKey] {
        [
            nameError(viewModel.nameIssue), nameError(viewModel.businessNameIssue),
            SocialHandleField.error(for: viewModel.socialHandle)
        ].compactMap { $0 }
    }

    private func nameError(_ issue: AccountRules.NameIssue?) -> LocalizedStringKey? {
        switch issue {
        case .empty: "account.error.nameEmpty"
        case .tooLong: "account.error.nameTooLong"
        case nil: nil
        }
    }
}
