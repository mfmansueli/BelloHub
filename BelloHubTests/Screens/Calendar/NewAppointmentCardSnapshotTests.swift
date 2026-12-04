//
//  NewAppointmentCardSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// What New appointment and Reschedule draw of their own in the new look (D170), in every snapshot cell. The guests'
/// name fields are native text fields, which `ImageRenderer` does not draw: the UI tests see them.
@MainActor
@Suite("New appointment card snapshots")
struct NewAppointmentCardSnapshotTests {
    @Test("The guests at the end of the card keep their words whole")
    func guests() async {
        await ComponentSnapshot("NewAppointmentGuestRows")
            .state("none yet") { _ in
                ListCard(dividerInset: Spacing.md) {
                    NewAppointmentGuestRows(
                        names: [], canAdd: true, onAdd: {}, onRename: { _, _ in }, onRemove: { _ in }
                    )
                }
            }
            .state("no more can be added") { _ in
                ListCard(dividerInset: Spacing.md) {
                    NewAppointmentGuestRows(
                        names: [], canAdd: false, onAdd: {}, onRename: { _, _ in }, onRemove: { _ in }
                    )
                }
            }
            .sweep()
    }

    @Test("The visit at the top of Reschedule keeps its words whole")
    func rescheduleHeader() async {
        let visit = makeAppointment(
            clientID: UUID(), daysFromNow: 3, minutes: 90, status: .confirmed, serviceName: "Limpeza de pele profunda"
        )
        await ComponentSnapshot("RescheduleVisitHeader")
            .state("long name and service") { context in
                RescheduleVisitHeader(
                    clientName: "Maria Fernanda de Albuquerque", appointment: visit, formatters: context.formatters
                )
                .environment(\.isOnMist, true)
            }
            .sweep()
    }
}
