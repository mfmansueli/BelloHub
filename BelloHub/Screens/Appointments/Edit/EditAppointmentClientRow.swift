//
//  EditAppointmentClientRow.swift
//  BelloHub
//

import SwiftUI

/// Who the visit is for, at the top of Edit appointment as in New appointment (CV-NA8): her face and name. Read-only:
/// a booked visit keeps its client.
struct EditAppointmentClientRow: View {
    let client: Client

    var body: some View {
        Section {
            LabeledContent {
                HStack(spacing: Spacing.sm) {
                    PhotoAvatar(name: client.name, ownerID: client.id, size: 36)
                    Text(verbatim: client.name).foregroundStyle(Palette.ink)
                }
            } label: {
                Text("newAppointment.section.client")
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("appointmentEdit.client")
        }
        .listRowBackground(Palette.surface)
    }
}
