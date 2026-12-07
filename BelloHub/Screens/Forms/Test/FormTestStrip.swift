//
//  FormTestStrip.swift
//  BelloHub
//

import SwiftUI

/// The lilac strip over every step of the test (D188, E; canvas formularios-refino item 7): the screens look like the
/// client's page, so this says at once that it is a test and nothing is sent or saved.
struct FormTestStrip: View {
    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(icon: .info)
                .iconFont(15, weight: .semibold)
                .accessibilityHidden(true)
            Text("formTest.strip")
                .font(Typography.metaStrong)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Palette.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.sm)
        .background(IconTile.Area.clients.wash)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formTest.strip")
    }
}
