//
//  HelpNoMailNotice.swift
//  BelloHub
//

import SwiftUI

/// No mail app took the message (Mail removed or no account): the support address to write to and a button that copies
/// it (SET-20). On the page, not in a system alert: the alert measured the sentence wider than it drew it, because the
/// address never breaks, and cut its end in some languages (MA-76).
struct HelpNoMailNotice: View {
    let onCopy: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            InlineNotice(
                style: .warning, title: Text("help.noMail.title"), message: Text(verbatim: message)
            )
            .accessibilityIdentifier("help.noMail.notice")
            Button(action: onCopy) { Text("help.noMail.copy") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("help.noMail.copyButton")
        }
    }

    /// The address reads left to right in every language.
    private var message: String {
        let address = BidiIsolate.wrapLeftToRight(SupportContact.email)
        return LocalizedStringResource(
            "help.noMail.message", defaultValue: "Write to \(address) from any email app."
        ).resolved(in: locale)
    }
}

#Preview {
    HelpNoMailNotice {}
        .padding()
}
