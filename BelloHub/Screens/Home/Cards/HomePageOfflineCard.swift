//
//  HomePageOfflineCard.swift
//  BelloHub
//

import SwiftUI

/// The first-day card of Home (HOME-01): her booking page is not online yet, and its one next step opens the booking
/// page settings, where Go online and what is still missing are. The primary action of Home while it shows: nothing
/// else on a first day moves her closer to a first online booking.
struct HomePageOfflineCard: View {
    let onPutOnline: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(alignment: .top, spacing: Spacing.row) {
                Image(icon: .globe)
                    .foregroundStyle(Palette.roseDeepText)
                    .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                    .background(
                        Palette.roseWash, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                    )
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("home.pageOffline.title")
                        .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text("home.pageOffline.message")
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: onPutOnline) { Text("home.pageOffline.action") }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("home.pageOffline.button")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.pageOffline")
    }
}

#Preview {
    HomePageOfflineCard(onPutOnline: {})
        .padding()
        .background(Palette.bg)
}
