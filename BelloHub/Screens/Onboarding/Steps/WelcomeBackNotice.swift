//
//  WelcomeBackNotice.swift
//  BelloHub
//

import SwiftUI

/// ENTRY-05, on About you when the server already knows her account: this iPhone has no records, they come back from
/// iCloud with the Apple Account she had or from a backup of the iPhone that had them (on a reinstall, an earlier
/// backup of this one, so the text names no "other iPhone"), and her address stays hers if she starts here. The link
/// opens Apple's page on restoring a backup (the app cannot do it: iOS restores a backup only while it sets the
/// iPhone up).
/// D102: when the vault syncs, her records come back from iCloud on their own, so the notice says so and waits for
/// them; once her profile has arrived it offers to open her workspace instead of setting it up again.
struct WelcomeBackNotice: View {
    /// Where her records come from when the vault syncs with iCloud.
    enum ICloudReturn {
        /// Waiting: nothing of hers has arrived yet.
        case looking
        /// Her profile arrived; `open` ends the setup on her own workspace.
        case found(open: @MainActor () -> Void)
    }

    /// `bellohub.app/ana`, or nil when the server has no address for her yet.
    let link: String?
    /// Nil when they can only come back from a backup (sync off, no iCloud account).
    var iCloud: ICloudReturn?

    @Environment(\.locale) private var locale

    /// Apple's article "Restore your iPhone from a backup"; it opens in the reader's language.
    private static let restoreHelpURL = URL(string: "https://support.apple.com/118105")

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            switch iCloud {
            case .found(let open):
                InlineNotice(
                    style: .info, title: Text("onb.welcomeBack.iCloud.foundTitle"),
                    message: Text("onb.welcomeBack.iCloud.foundMessage")
                )
                .accessibilityIdentifier("onboarding.welcomeBack.found")
                // Secondary: Continue stays the step's one primary action, for starting again instead.
                Button { open() } label: { Text("onb.welcomeBack.iCloud.open") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("onboarding.welcomeBack.openRecords")
            case .looking:
                InlineNotice(
                    style: .info, title: Text("onb.welcomeBack.title"), message: Text("onb.welcomeBack.iCloud.message")
                )
                .accessibilityIdentifier("onboarding.welcomeBack")
                HStack(spacing: Spacing.sm) {
                    ProgressView()
                    Text("onb.welcomeBack.iCloud.looking").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("onboarding.welcomeBack.looking")
                restoreLink
            case nil:
                // The notice's id sits on the notice itself: on the stack it would replace the link's own id.
                InlineNotice(style: .info, title: Text("onb.welcomeBack.title"), message: Text(message))
                    .accessibilityIdentifier("onboarding.welcomeBack")
                restoreLink
            }
        }
    }

    /// Restoring a backup stays the way back when iCloud has nothing (another Apple Account, sync off).
    @ViewBuilder
    private var restoreLink: some View {
        if let url = Self.restoreHelpURL {
            Link(destination: url) { Text("onb.welcomeBack.restore") }
                .font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityIdentifier("onboarding.welcomeBack.restoreLink")
        }
    }

    private var message: String {
        guard let link else {
            return String(localized: LocalizedStringResource("onb.welcomeBack.message", locale: locale))
        }
        let address = BidiIsolate.wrapLeftToRight(link)
        return LocalizedStringResource(
            "onb.welcomeBack.messageWithLink",
            defaultValue: """
                This iPhone has no records yet. Sign in to iCloud with the Apple Account you used before and they come \
                back on their own, or restore a backup of the iPhone that had them. Or start again below. Your booking \
                link \(address) stays yours.
                """
        ).resolved(in: locale)
    }
}
