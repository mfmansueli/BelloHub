//
//  PageThumbnailCard.swift
//  BelloHub
//

import SwiftUI

/// Her page in miniature (MR-BB1, BB13, BB14, D286), drawn like the client's page from her own data, so it shows with
/// no connection. Every part is a button to the screen that changes it (BB2); a part that needs attention carries the
/// outline. Under it, "See the whole page" opens the real page in preview mode (BB11). At the accessibility text
/// sizes a miniature cannot be read, so one row takes its place (BB17). While her settings load, a skeleton (BB15).
struct PageThumbnailCard: View {
    let thumbnail: PageThumbnail?
    let onOpen: (PageThumbnail.Part) -> Void
    let onSeeWhole: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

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
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("bookingSettings.thumbnail")
    }

    private func linkPart(_ link: String, _ page: PageThumbnail) -> some View {
        part(.link, page) {
            Text(verbatim: link).font(Typography.footnote).foregroundStyle(Palette.ink2)
                // A bare address is not a readable label (ar audit, W8): said with the link card's title, as
                // BookingLinkCard does.
                .accessibilityLabel(Text(verbatim: "\(linkTitle), \(link)"))
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.xs)
                .background(Palette.sunken, in: Capsule())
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
            .foregroundStyle(filled ? Palette.onAction : Palette.ink)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
            .background(filled ? Palette.action : Palette.sunken, in: Capsule())
    }

    /// One tappable part: a button to its editor, with the outline while it needs attention.
    private func part<Content: View>(
        _ part: PageThumbnail.Part, _ page: PageThumbnail, @ViewBuilder content: () -> Content
    ) -> some View {
        Button { onOpen(part) } label: {
            // The inset keeps the attention outline off the words.
            // At least 44 pt high: a one-line part (where she works) answered in 27 pt (W8 audit).
            content().padding(Spacing.xs)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .litOutline(page.attention.contains(part))
        .accessibilityIdentifier("bookingSettings.thumbnail.\(part.rawValue)")
    }
}
