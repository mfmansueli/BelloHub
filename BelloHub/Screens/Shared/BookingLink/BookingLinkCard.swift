//
//  BookingLinkCard.swift
//  BelloHub
//

import SwiftUI

/// The dark card at the top of the booking page settings: her link, a line saying clients need nothing installed, what
/// the link does right now (online, or only a preview until she goes online), the next step as its one orange button
/// (the approved board V2-App-Pagina) and Copy and Share. Before she chose an address the next step is to choose it.
/// "Go online" keeps its words and style and is never disabled (D261): with something missing the screen validates in
/// place instead of publishing. Under the status, "Not online yet · 1 item missing" and a quiet "See what's missing"
/// let her look first. Once online, "View my page" opens it as clients see it (SET-04) and is the one orange action
/// (MR-BB13); Copy and Share are the small hero glass side by side under it. The card is the prototype's hero, with the
/// hero palette's text colors, which are measured on its gradient.
struct BookingLinkCard<Destination: View>: View {
    let link: BookingLink?
    let shareMessage: String
    let isCopied: Bool
    let state: PublishState
    let onCopy: () -> Void
    let onGoOnline: () -> Void
    /// How many required items her page still misses before it can go online (`GoOnlineMinimums`); 0 when none.
    var missingCount = 0
    /// "See what's missing": shows the missing rows without the attempt; nil where the screen has no list.
    var onSeeMissing: (() -> Void)?
    /// Writes the return day of a paused page in the status ("Paused until Jan 5", MR-BB14); without it the status
    /// says only that the page takes no bookings.
    var formatters: Formatters?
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
                // The status and its quiet accent link sit above the address (MR-BB1, services B2, FD-55): she reads
                // where the page stands before the address itself.
                Text(
                    spoken: PublishStatusText.linkStatus(state, missing: missingCount, formatters: formatters),
                    locale: locale
                )
                    .font(Typography.metaStrong).foregroundStyle(HeroPalette.ink2)
                    .accessibilityIdentifier(statusIdentifier)
                if let onSeeMissing, !state.isLive, missingCount > 0 {
                    Button(action: onSeeMissing) { Text("goOnline.seeMissing") }
                        .buttonStyle(.belloOnHeroLink)
                        .accessibilityIdentifier("bookingSettings.seeMissingButton")
                }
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
                buttons
            }
        }
    }

    @ViewBuilder
    private var buttons: some View {
        if let link {
            if state.isLive {
                viewPageButton(link)
            } else {
                goOnlineButton
            }
            FittingRow(spacing: Spacing.row, fillsWidth: true) {
                Button(action: onCopy) {
                    Label {
                        Text(isCopied ? "bookingSettings.link.copied" : "shareLink.copy.short")
                    } icon: {
                        Image(icon: isCopied ? .check : .copy)
                    }
                }
                // The hero is dark in both appearances: a secondary here is the hero's own level (BTN-1), small so
                // the pair shares one line (MR-BB13); FittingRow still stacks them when a word would not fit.
                .buttonStyle(.belloCompactOnHero)
                // The short word on the glass; VoiceOver hears what it copies.
                .accessibilityLabel(Text(isCopied ? "bookingSettings.link.copied" : "bookingSettings.link.copy"))
                .accessibilityIdentifier("bookingSettings.copyButton")
                ClientLinkShareButton(message: ClientLinkMessage(sentence: shareMessage, url: link.url)) {
                    Label { Text("bookingSettings.link.share") } icon: { Image(icon: .share) }
                }
                .buttonStyle(.belloCompactOnHero)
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
        .buttonStyle(.belloPrimary)
        .accessibilityIdentifier("bookingSettings.viewPageButton")
        .safariCover(isPresented: $showsPage, url: link.url)
    }

    private var goOnlineButton: some View {
        Button(action: onGoOnline) { Text("publish.action.goOnline") }
            .buttonStyle(.belloPrimary)
            .buttonLoading(isPublishing)
            .accessibilityIdentifier("bookingSettings.goOnlineButton")
    }
}
