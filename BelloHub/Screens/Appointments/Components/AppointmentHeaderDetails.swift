//
//  AppointmentHeaderDetails.swift
//  BelloHub
//

import SwiftUI

/// What the header says, under the summary: only at the accessibility sizes, where the top is one line (13J).
struct AppointmentHeaderDetails: View {
    let client: Client
    let appointment: Appointment
    let isFirstVisit: Bool
    let plan: PreVisitChecklist.Plan?
    let formatters: Formatters
    let now: Date
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                AppointmentWhenLine(appointment: appointment, formatters: formatters, now: now)
                AppointmentChips(
                    appointment: appointment, isFirstVisit: isFirstVisit, clientID: client.id, plan: plan,
                    formatters: formatters
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
