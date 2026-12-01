//
//  ServiceAreaField.swift
//  BelloHub
//

import SwiftUI

/// "Area you cover" for home visits (D115): one short line clients read on her page, at most 80 characters, and under
/// it the time between clients the app suggests for the trip. The setup's step and More, Booking page share it.
struct ServiceAreaField: View {
    @Binding var text: String
    let identifier: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            BelloTextField(
                title: "workplace.area.optional", text: Binding(
                    get: { text }, set: { text = String($0.prefix(BookingSetup.serviceAreaLimit)) }
                ),
                prompt: "workplace.area.prompt", identifier: identifier
            )
            FooterNote(text: "workplace.area.travel \(TimeBetweenClients.travelMinutes)", icon: .homeVisit)
        }
    }
}
