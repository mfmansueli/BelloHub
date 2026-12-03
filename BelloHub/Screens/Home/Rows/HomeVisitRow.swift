//
//  HomeVisitRow.swift
//  BelloHub
//

import SwiftUI

/// One visit of "The rest of today" (9A): avatar, the client, the service, and a pill only when there is something to
/// say about it (a first visit, at the client's, not confirmed). The time is at the end (`ListRowContent`, ROW-1:
/// beside a long name the chip's word was squeezed letter by letter). The whole row opens the visit; at accessibility
/// sizes the time goes under the service too.
struct HomeVisitRow: View {
    let visit: AgendaDigest.Visit
    let formatters: Formatters

    private var appointment: Appointment { visit.appointment }

    var body: some View {
        NavigationLink(value: AgendaRoute.appointment(id: appointment.id)) {
            ListRowContent(
                title: Text(verbatim: visit.clientName), accessories: [.figure(formatters.time(appointment.startsAt))]
            ) {
                PhotoAvatar(name: visit.clientName, ownerID: appointment.clientID, size: Spacing.touchTarget)
            } details: {
                Text(verbatim: appointment.serviceName)
            } badges: {
                if visit.isFirst { FirstVisitChip() }
                // A confirmed visit is the normal one, so it says nothing.
                if appointment.status != .confirmed { AppointmentStatusChip(status: appointment.status) }
                if appointment.isHomeVisit { HomeVisitChip() }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(minHeight: Spacing.gloveTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("home.visit.\(appointment.id.uuidString)")
        .rotorStop(HomeRotorEntries.stopID(appointment.id))
    }
}
