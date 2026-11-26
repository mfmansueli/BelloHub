//
//  WelcomeBackNotice.swift
//  BelloHub
//

import SwiftUI

/// ENTRY-05, on About you when the server already knows her account: this iPhone has no records, they come back only
/// from a backup of the iPhone that had them (on a reinstall, an earlier backup of this one, so the text names no
/// "other iPhone"), and her address stays hers if she starts here. The link opens Apple's page on
/// restoring a backup (the app cannot do it: iOS restores a backup only while it sets the iPhone up).
struct WelcomeBackNotice: View {
    /// `bellohub.app/ana`, or nil when the server has no address for her yet.
    let link: String?

    @Environment(\.locale) private var locale

    /// Apple's article "Restore your iPhone from a backup"; it opens in the reader's language.
    private static let restoreHelpURL = URL(string: "https://support.apple.com/118105")

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            // The notice's id sits on the notice itself: on the stack it would replace the link's own id.
            InlineNotice(style: .info, title: Text("onb.welcomeBack.title"), message: Text(message))
                .accessibilityIdentifier("onboarding.welcomeBack")
            if let url = Self.restoreHelpURL {
                Link(destination: url) { Text("onb.welcomeBack.restore") }
                    .font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                    .frame(minHeight: Spacing.touchTarget)
                    .accessibilityIdentifier("onboarding.welcomeBack.restoreLink")
            }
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
                This iPhone has no records yet. They come back only from a backup of the iPhone that had them: restore \
                that backup to bring them here, or start again below. Your booking link \(address) stays yours.
                """
        ).resolved(in: locale)
    }
}
