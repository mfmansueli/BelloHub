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

    @Test("Moved, after Edit saved a new time, keeps its words whole (D338)")
    func moved() async {
        let visit = makeAppointment(
            clientID: UUID(), daysFromNow: 3, minutes: 90, status: .booked, serviceName: "Limpeza de pele profunda"
        )
        await ComponentSnapshot("EditAppointmentMovedView")
            .state("long name") { context in
                EditAppointmentMovedView(
                    moved: visit, clientName: "Maria Fernanda de Albuquerque", formatters: context.formatters
                )
            }
            .sweep()
    }
}
