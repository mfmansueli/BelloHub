//
//  CalendarLinkCard.swift
//  BelloHub
//

import SwiftUI

/// On a working day with nothing booked yet, the next step: send her booking link, so clients fill the day themselves
/// (D118). It replaces the "Add an appointment" button and the "Nothing booked" line: the free time below already books
/// at a tap. While her page is not online the link would lead nowhere, so the card offers the Booking page instead,
/// where she puts it online.
struct CalendarLinkCard: View {
    let onOpenBookingPage: () -> Void

    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(ProfileService.self) private var profile
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let link = bookingSetup.messageLink
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Spacing.row) {
                    lead(isOnline: link != nil)
                    action(link).frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                HStack(alignment: .center, spacing: Spacing.row) {
                    lead(isOnline: link != nil)
                    action(link).fixedSize(horizontal: true, vertical: false)
                }
            }
        }
        .padding(Spacing.md)
        .belloCard()
        .padding(.horizontal, Spacing.gutter)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("calendar.linkCard")
    }

    private func lead(isOnline: Bool) -> some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            IconTile(icon: .link, tint: .rose)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("calendar.linkCard.title").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(isOnline ? "calendar.linkCard.message" : "calendar.linkCard.offline.message")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private func action(_ link: BookingLink?) -> some View {
        if let link {
            ShareLink(
                item: link.url,
                message: Text(verbatim: ShareTexts(profile: profile.profile, link: link).shareMessage)
            ) {
                Text("calendar.linkCard.send")
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("calendar.linkCard.send")
        } else {
            Button(action: onOpenBookingPage) { Text("home.pageOffline.open") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("calendar.linkCard.open")
        }
    }
}
