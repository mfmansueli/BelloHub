//
//  BookingLinkCard.swift
//  BelloHub
//

import SwiftUI

/// The dark card at the top of the booking page settings: her link, a line saying clients need nothing installed, what
/// the link does right now (online, or only a preview until she goes online), the next step as its one orange button
/// (the approved board V2-App-Pagina) and Copy and Share. Before she chose an address the next step is to choose it.
/// While her page cannot go online for lack of a service, it opens Services instead of failing (SET-16); once online,
/// "View my page" opens it as clients see it (SET-04), and nothing is orange. The card is the prototype's hero, with
/// the hero palette's text colors, which are measured on its gradient.
struct BookingLinkCard<Destination: View>: View {
    let link: BookingLink?
    let shareMessage: String
    let isCopied: Bool
    let state: PublishState
    let onCopy: () -> Void
    let onGoOnline: () -> Void
    /// True when going online would fail for lack of an active service: the button then opens Services (on the More
    /// stack, which owns `MoreRoute`).
    var needsService = false
    @ViewBuilder let chooseAddress: () -> Destination

    @State private var showsPage = false
    @Environment(\.locale) private var locale

    /// "Your booking link", for the address's accessibility label (Text concatenation is deprecated in iOS 26).
    private var linkTitle: String {
        String(localized: LocalizedStringResource("bookingSettings.link.title").localized(in: locale))
    }

    var body: some View {
        HeroCard {
            VStack(alignment: .leading, spacing: Spacing.row) {
                Text("bookingSettings.link.title")
                    .font(Typography.metaStrong).foregroundStyle(HeroPalette.ink2)
                if let link {
                    Text(verbatim: link.display)
                        .font(Typography.subtitle).foregroundStyle(HeroPalette.ink)
                        .environment(\.layoutDirection, .leftToRight)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        // A bare address ("bellohub.app/maria-silva") is not a readable label for VoiceOver or
                        // the accessibility audit; the card's title says what it is.
                        .accessibilityLabel(Text(verbatim: "\(linkTitle), \(link.display)"))
                        .accessibilityIdentifier("bookingSettings.linkText")
                } else {
                    Text("bookingSettings.link.noAddress")
                        .font(Typography.subtitle).foregroundStyle(HeroPalette.ink)
                        .accessibilityIdentifier("bookingSettings.linkText")
                }
                Text("bookingSettings.link.subtitle").font(Typography.meta).foregroundStyle(HeroPalette.ink2)
                Text(PublishStatusText.linkStatus(state).localized(in: locale))
                    .font(Typography.metaStrong).foregroundStyle(HeroPalette.ink2)
                    .accessibilityIdentifier(statusIdentifier)
                buttons
            }
        }
    }

    @ViewBuilder
    private var buttons: some View {
        if let link {
            if state.isLive {
                viewPageButton(link)
            } else if needsService {
                addServiceButton
            } else {
                goOnlineButton
            }
            FittingRow(spacing: Spacing.row, fillsWidth: true) {
                Button(action: onCopy) {
                    Text(isCopied ? "bookingSettings.link.copied" : "bookingSettings.link.copy")
                }
                // The hero is dark in both appearances: a secondary here is the hero's own level (BTN-1).
                .buttonStyle(.belloOnHero)
                .accessibilityIdentifier("bookingSettings.copyButton")
                ClientLinkShareButton(message: ClientLinkMessage(sentence: shareMessage, url: link.url)) {
                    Label { Text("bookingSettings.link.share") } icon: { Image(icon: .share) }
                }
                .buttonStyle(.belloOnHero)
                .accessibilityIdentifier("bookingSettings.shareButton")
            }
        } else {
            chooseAddress()
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("bookingSettings.chooseAddressButton")
        }
    }

    private var statusIdentifier: String {
        state.isLive ? "bookingSettings.onlineStatus" : "bookingSettings.notOnline"
    }

    private var isPublishing: Bool {
        if case .publishing = state { true } else { false }
    }

    private func viewPageButton(_ link: BookingLink) -> some View {
        Button { showsPage = true } label: {
            Label { Text("bookingSettings.link.viewPage") } icon: { Image(icon: .globe) }
        }
        .buttonStyle(.belloOnHero)
        .accessibilityIdentifier("bookingSettings.viewPageButton")
        .safariCover(isPresented: $showsPage, url: link.url)
    }

    private var addServiceButton: some View {
        NavigationLink(value: MoreRoute.services) { Text("bookingSettings.link.addService") }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("bookingSettings.addServiceButton")
    }

    private var goOnlineButton: some View {
        Button(action: onGoOnline) { Text("publish.action.goOnline") }
            .buttonStyle(.belloPrimary)
            .buttonLoading(isPublishing)
            .accessibilityIdentifier("bookingSettings.goOnlineButton")
    }
}
