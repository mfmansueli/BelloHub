//
//  AppointmentVisitAddressCard.swift
//  BelloHub
//

import SwiftUI

/// D236: the address the client sent for a home visit, with "Open in Maps": Apple Maps, and Google Maps or Waze when
/// they are on this iPhone. A native menu, so VoiceOver and the keyboard reach every app the same way.
struct AppointmentVisitAddressCard: View {
    let address: VisitAddress
    let mapApps: [MapApp]
    let onOpen: (MapApp) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Label { Text("appointment.visitAddress.title") } icon: { Image(icon: .homeVisit) }
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                ForEach(Array(address.lines.enumerated()), id: \.offset) { _, line in
                    Text(verbatim: line)
                        .font(Typography.body)
                        .foregroundStyle(Palette.ink)
                }
                if let directions = address.directions {
                    Text(verbatim: directions)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("appointment.visitAddress")
            Menu {
                ForEach(mapApps) { app in
                    Button { onOpen(app) } label: { Text(app.label) }
                        .accessibilityIdentifier("appointment.visitAddress.map.\(app.rawValue)")
                }
            } label: {
                Label { Text("appointment.visitAddress.openMaps") } icon: { Image(icon: .mapPin) }
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("appointment.visitAddress.openMaps")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.tile)
    }
}
