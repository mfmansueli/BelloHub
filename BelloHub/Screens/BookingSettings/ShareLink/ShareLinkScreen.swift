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

    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(ProfileService.self) private var profile
    @Environment(PublishingService.self) private var publishing

    var body: some View {
        if let editor {
            let stored = profile.profile
            ShareLinkView(
                editor: editor, publishing: publishing, displayName: stored?.displayName ?? "",
                businessName: stored?.businessName ?? "",
                localization: stored.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en
            )
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.bg)
                .task {
                    try? await bookingSetup.load(
                        timeZoneID: profile.profile?.timeZoneID ?? TimeZone.current.identifier
                    )
                    editor = BookingSetupEditor(service: bookingSetup)
                }
        }
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: nil)
    NavigationStack { ShareLinkScreen() }
        .environment(BookingSetupService(vault: vault))
        .environment(ProfileService(vault: vault))
        .environment(PublishingService.preview)
}
#endif
