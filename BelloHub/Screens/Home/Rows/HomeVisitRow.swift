//
//  HomeVisitRow.swift
//  BelloHub
//

import SwiftUI

/// One visit of "The rest of today": avatar, the client, the service and the status chip under them, the time at the
/// end (`ListRowContent`, ROW-1: beside a long name the chip's word was squeezed letter by letter). The whole row
/// opens the visit; at accessibility sizes the time goes under the service too.
struct HomeVisitRow: View {
    let visit: AgendaDigest.Visit
    let formatters: Formatters

    private var appointment: Appointment { visit.appointment }

    var body: some View {
        NavigationLink(value: AgendaRoute.appointment(id: appointment.id)) {
            ListRowContent(
                title: Text(verbatim: visit.clientName), accessories: [.figure(formatters.time(appointment.startsAt))]
            ) {
                PhotoAvatar(name: visit.clientName, ownerID: appointment.clientID, size: 52)
            } details: {
                Text(verbatim: appointment.serviceName)
            } badges: {
                AppointmentStatusChip(status: appointment.status)
                if appointment.isHomeVisit { HomeVisitChip() }
            }
            .padding(Spacing.md)
            .frame(minHeight: 72)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("home.visit.\(appointment.id.uuidString)")
        .rotorStop(HomeRotorEntries.stopID(appointment.id))
    }
}
