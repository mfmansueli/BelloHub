//
//  EditAppointmentTimeSection.swift
//  BelloHub
//

import SwiftUI

/// Date and time on Edit appointment (CV-NA8, D338): the days with room, the free times with the visit's own chosen,
/// and the lines about the chosen time (decision 9: none blocks; an overlap offers "Pick another time"). Reschedule
/// opens the sheet scrolled here. While the times load it is their shape; a failure says so with Try again, and the
/// rest of the visit stays editable.
struct EditAppointmentTimeSection: View {
    @Bindable var time: RescheduleViewModel
    let formatters: Formatters
    let onPickAnother: () -> Void

    /// Where Reschedule and "Pick another time" scroll to.
    static let anchor = "appointmentEdit.timeSection"

    var body: some View {
        Section {
            content
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                // On the row, not the section: the list scrolls to rows.
                .id(Self.anchor)
        } header: {
            Text("newAppointment.section.time").foregroundStyle(Palette.ink2)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch time.phase {
        case .loading:
            VStack(spacing: Spacing.row) {
                Skeleton(height: 44)
                Skeleton(height: 88, cornerRadius: Radius.card)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("scheduling.loading"))
            .accessibilityIdentifier("reschedule.loading")
        case .notFound:
            ErrorNotice(
                message: time.errorMessage ?? String(interface: LocalizedStringResource("reschedule.error.load")),
                actionTitle: "scheduling.tryAgain"
            ) { time.load() }
            .accessibilityIdentifier("reschedule.error")
        case .closed, .moved:
            EmptyView()
        case .choosing:
            VStack(alignment: .leading, spacing: 0) {
                SchedulingTimeSection(
                    idPrefix: "reschedule", formatters: formatters, day: time.day, start: time.start,
                    slots: time.slots, moreSlots: time.moreSlots, offeredDays: time.offeredDays.map(\.day),
                    onSelectDay: time.selectDay, onSelectStart: time.selectStart, onSelectMinutes: time.selectTime
                )
                warnings
            }
        }
    }

    @ViewBuilder
    private var warnings: some View {
        let text = SchedulingWarningText(
            clientName: time.client?.name ?? "", serviceName: time.appointment?.serviceName ?? "",
            neighbour: { _ in nil }, catalog: nil, formatters: formatters
        )
        let entries = text.entries(for: time.warnings)
        if !entries.isEmpty {
            SchedulingWarningsView(entries: entries, idPrefix: "reschedule", onPickAnother: onPickAnother)
                .padding(.top, Spacing.md)
        }
    }
}
