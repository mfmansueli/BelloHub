//
//  ShareLinkScreen.swift
//  BelloHub
//

import SwiftUI

/// 6.8 Share your link as a screen of its own on the More stack (`MoreRoute.shareLink`), for doors outside the booking
/// page settings: Integrations' "Instagram bio link" opens it straight on the Instagram text (SET-19). Reads the
/// Services and makes the editor once; `ShareLinkView` does the rest.
struct ShareLinkScreen: View {
    @State private var editor: BookingSetupEditor?
    /// Her booking settings could not be read (S26): the screen says so with a retry instead of opening on an empty
    /// address, which would offer to save over the one she has.
    @State private var loadFailed = false

    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(ProfileService.self) private var profile
    @Environment(PublishingService.self) private var publishing
    @Environment(ToastService.self) private var toasts

    var body: some View {
        if let editor {
            let stored = profile.profile
            ShareLinkView(
                editor: editor, publishing: publishing, displayName: stored?.displayName ?? "",
                businessName: stored?.businessName ?? "",
                localization: stored.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en, toasts: toasts
            )
        } else if loadFailed {
            ScrollView {
                ErrorNotice(message: loadFailureMessage, actionTitle: "bookingSetup.retry", action: retry)
                    .accessibilityIdentifier("shareLink.loadError")
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.top, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("shareLink.title"))
            .navigationBarTitleDisplayMode(.inline)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.bg)
                .task { await load() }
        }
    }

    // MARK: - Private

    private var loadFailureMessage: String {
        String(interface: LocalizedStringResource(
            "bookingSetup.error.load",
            defaultValue: """
            We could not read your booking settings. Check that your iPhone is unlocked and try again.
            """
        ))
    }

    private func load() async {
        do {
            try await bookingSetup.load(timeZoneID: profile.profile?.timeZoneID ?? TimeZone.current.identifier)
            editor = BookingSetupEditor(service: bookingSetup)
        } catch {
            loadFailed = true
        }
    }

    /// Back to the spinner, whose task reads again.
    private func retry() {
        loadFailed = false
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: nil)
    NavigationStack { ShareLinkScreen() }
        .environment(BookingSetupService(vault: vault))
        .environment(ProfileService(vault: vault))
        .environment(PublishingService.preview)
        .environment(ToastService())
}
#endif
