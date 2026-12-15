//
//  PageThumbnailCard.swift
//  BelloHub
//

import SwiftUI

/// Her page in miniature (MR-BB1, BB13, BB14, D286), drawn like the client's page from her own data, so it shows with
/// no connection. Every part is a button to the screen that changes it (BB2), a card with a pencil that says so; a
/// part that needs attention carries the outline. The miniature is drawn on the page's own paper, light as clients
/// first meet it, under its address bar, so it reads as her page and not as one more card of the app (FD-31). Under
/// it, "See the whole page" opens the real page in preview mode (BB11). At the accessibility text sizes a miniature
/// cannot be read, so one row takes its place (BB17). While her settings load, a skeleton (BB15).
struct PageThumbnailCard: View {
    let thumbnail: PageThumbnail?
    let onOpen: (PageThumbnail.Part) -> Void
    let onSeeWhole: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale
    /// Her appearance, read before the paper forces light: the paper's edge is drawn only on the light mist.
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            ListCard(dividerInset: 72) {
                Button(action: onSeeWhole) {
                    SettingsRow(
                        icon: .globe, area: .agenda, title: Text("bookingSettings.thumbnail.seeAsClients"),
                        showsChevron: true
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("bookingSettings.thumbnail.seeAsClients")
            }
        } else if let thumbnail {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                miniature(thumbnail)
                Button(action: onSeeWhole) { Text("bookingSettings.thumbnail.seeWhole") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("bookingSettings.thumbnail.seeWhole")
            }
        } else {
            Skeleton(height: 280)
                .accessibilityIdentifier("bookingSettings.thumbnail.loading")
        }
    }

    /// "Your booking link", for the address's accessibility label.
    private var linkTitle: String {
        String(localized: LocalizedStringResource("bookingSettings.link.title").localized(in: locale))
    }

    // MARK: - Miniature

    private func miniature(_ page: PageThumbnail) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if let link = page.link { linkPart(link, page) }
            part(.name, page) { header(page) }
            if let place = page.place {
                part(.place, page) {
                    Text(verbatim: place).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
            }
            if let training = page.training {
                part(.training, page) {
                    block(title: Text("bookingSettings.thumbnail.training")) {
                        Text(verbatim: training).font(Typography.meta).foregroundStyle(Palette.ink)
                    }
                }
            }
            if !page.services.isEmpty {
                part(.services, page) {
                    block(title: Text("services.title")) {
                        ForEach(page.services) { line in serviceLine(line) }
                    }
                }
            }
            if let paused = page.pausedLines {
                Text(verbatim: paused.joined(separator: " ")).font(Typography.meta).foregroundStyle(Palette.ink)
                    .padding(Spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.amberBg, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    .accessibilityIdentifier("bookingSettings.thumbnail.paused")
            } else {
                part(.book, page) { pageButton(Text("bookingSettings.thumbnail.book"), filled: true) }
            }
            part(.whatsApp, page) {
                pageButton(Text(spoken: LocalizedStringResource(
                    "bookingSettings.thumbnail.whatsApp", defaultValue: "Message \(page.firstName) on WhatsApp"
                ), locale: locale), filled: false)
            }
        }
        .padding(Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.bg, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        // On the light mist the paper's edge barely shows, so it gets a hairline (MR-BB18, FD-79); on the dark mist
        // the light paper stands out by itself.
        .overlay {
            if colorScheme == .light {
                RoundedRectangle(cornerRadius: Radius.card, style: .continuous).strokeBorder(Palette.hairline)
            }
        }
        // The page's paper: the light tokens whatever her appearance, measured as the light page
        // (PaletteContrastTests).
        .environment(\.colorScheme, .light)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("bookingSettings.thumbnail")
    }

    private func linkPart(_ link: String, _ page: PageThumbnail) -> some View {
        part(.link, page) {
            // The page's address bar, as a browser shows it over the page.
            HStack(spacing: Spacing.xs) {
                Image(icon: .lock).font(Typography.footnote).accessibilityHidden(true)
                Text(verbatim: link).font(Typography.footnote).lineLimit(1)
            }
            .foregroundStyle(Palette.ink2)
            // A bare address is not a readable label (ar audit, W8): said with the link card's title, as
            // BookingLinkCard does.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: "\(linkTitle), \(link)"))
            .frame(maxWidth: .infinity)
        }
    }

    private func header(_ page: PageThumbnail) -> some View {
        HStack(spacing: Spacing.row) {
            Text(verbatim: page.initials)
                .font(Typography.emphasis).foregroundStyle(Palette.selectionInk)
                .frame(width: 48, height: 48)
                .background(Palette.selectionFill, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: page.name).font(Typography.emphasis).foregroundStyle(Palette.ink)
                if let detail = page.detail {
                    Text(verbatim: detail).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
            }
        }
    }

    private func block<Content: View>(title: Text, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            title.font(Typography.footnoteStrong).foregroundStyle(Palette.ink2)
            content()
        }
    }

    private func serviceLine(_ line: PageThumbnail.ServiceLine) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
            let words: String = "\(line.name) · \(line.length)"
            Text(spoken: words, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let price = line.price {
                // The currency keeps its left-to-right isolate on screen, not in what VoiceOver reads (ar, W8 audit).
                Text(spoken: price, locale: locale).font(Typography.metaStrong).foregroundStyle(Palette.ink)
            } else {
                StatusChip.valueMissing
            }
        }
    }

    private func pageButton(_ title: Text, filled: Bool) -> some View {
        title.font(Typography.metaStrong)
            .foregroundStyle(filled ? Palette.onAction : Palette.roseText)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
            .background(filled ? Palette.action : Palette.surface, in: Capsule())
            .overlay { if !filled { Capsule().strokeBorder(Palette.hairline) } }
    }

    /// The parts that are blocks of the page: a white card with the pencil in its corner. The address bar and the two
    /// buttons are drawn as the page draws them.
    private func isCard(_ part: PageThumbnail.Part) -> Bool {
        switch part {
        case .name, .place, .training, .services: true
        case .link, .book, .whatsApp: false
        }
    }

    /// One tappable part: a button to its editor, with the outline while it needs attention.
    private func part<Content: View>(
        _ part: PageThumbnail.Part, _ page: PageThumbnail, @ViewBuilder content: () -> Content
    ) -> some View {
        Button { onOpen(part) } label: {
            // The inset keeps the attention outline off the words.
            // At least 44 pt high: a one-line part (where she works) answered in 27 pt (W8 audit).
            content().padding(isCard(part) ? Spacing.row : Spacing.xs)
                .padding(.trailing, isCard(part) ? Spacing.md : 0)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .background {
                    if isCard(part) {
                        RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).fill(Palette.surface)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if isCard(part) {
                        Image(icon: .pencil).font(Typography.footnote).foregroundStyle(Palette.ink2)
                            .padding(Spacing.sm)
                            .accessibilityHidden(true)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .litOutline(page.attention.contains(part))
        .accessibilityIdentifier("bookingSettings.thumbnail.\(part.rawValue)")
    }
}
