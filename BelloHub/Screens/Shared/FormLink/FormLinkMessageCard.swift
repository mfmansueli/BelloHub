//
//  FormLinkMessageCard.swift
//  BelloHub
//

import SwiftUI

/// What the client gets: the sentence that says what the link is, the address in full and Copy for both (D148). The
/// address shows only when it exists.
struct FormLinkMessageCard: View {
    let viewModel: FormSendViewModel

    var body: some View {
        MessageBubble {
            if let message = viewModel.message {
                Text(verbatim: message.sentence)
                    .font(Typography.callout)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
                    .accessibilityIdentifier("formLink.message")
            }
            addressRow
        }
        // .contain keeps Copy its own identifier: on a plain container the card's id would replace it.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formLink.addressCard")
    }

    /// The address, or a quiet placeholder while the server answers.
    private var addressRow: some View {
        HStack(spacing: Spacing.row) {
            Group {
                if let address = viewModel.address {
                    // As she would read it aloud, with no "https://" (1T); Copy takes the whole address.
                    Text(verbatim: Self.shown(address.url))
                        .font(Typography.callout)
                        .foregroundStyle(IconTile.Area.messages.icon)
                        .textSelection(.enabled)
                        .environment(\.layoutDirection, .leftToRight)
                        .accessibilityIdentifier("formLink.address")
                } else if viewModel.isLoadingAddress {
                    ProgressView().accessibilityLabel(Text("formLink.address.loading"))
                } else {
                    Button { viewModel.loadAddress() } label: { Text("formLink.address.retry") }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("formLink.address.retry")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { viewModel.copy() } label: { Text("formLink.copy") }
                .buttonStyle(.belloLink)
                .disabled(viewModel.message == nil)
                .accessibilityLabel(Text("formLink.copy.label"))
                .accessibilityIdentifier("formLink.copyButton")
        }
    }

    private static func shown(_ url: URL) -> String {
        (url.host() ?? "") + url.path()
    }
}
