//
//  HomeVisitChip.swift
//  BelloHub
//

import SwiftUI

/// D116: "Home visit", the one badge every row and card of a visit shows when she goes to the client. A word in a
/// `StatusChip` (never color alone), in the slate `StatusPalette.place` so it never reads as the visit's status.
struct HomeVisitChip: View {
    var body: some View {
        StatusChip(label: "appointment.homeVisit.chip", style: StatusPalette.place)
            .accessibilityIdentifier("appointment.homeVisitChip")
    }
}

#if DEBUG
#Preview {
    HStack {
        AppointmentStatusChip(status: .confirmed)
        HomeVisitChip()
    }
    .padding()
    .background(Palette.bg)
}
#endif
