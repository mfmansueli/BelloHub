//
//  AppointmentChips.swift
//  BelloHub
//

import SwiftUI

/// The pills of a visit: how it stands ("First visit" while a first one is confirmed, 9E), at the client's, late, and
/// the treatment plan it counts for, which is a link.
struct AppointmentChips: View {
    let appointment: Appointment
    let isFirstVisit: Bool
    let clientID: UUID
    let plan: PreVisitChecklist.Plan?
    let formatters: Formatters
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                if isFirstVisit, appointment.status == .confirmed {
                    FirstVisitChip()
                } else {
                    AppointmentStatusChip(status: appointment.status)
                }
                if appointment.isHomeVisit { HomeVisitChip() }
                if let late = appointment.lateByMinutes, late > 0, appointment.status.holdsTime {
                    HStack(spacing: Spacing.sm) {
                        StatusChip(label: "appointment.late.chip", style: StatusPalette.pending)
                        Text(verbatim: formatters.minutes(late)).font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("appointment.lateChip")
                }
            }
            if let plan { planChip(plan) }
        }
    }

    /// A chip that is a link: the capsule stays chip-sized, the tap area is 44 pt high.
    private func planChip(_ plan: PreVisitChecklist.Plan) -> some View {
        NavigationLink(value: AgendaRoute.sessionPlan(clientID: clientID, planID: plan.planID)) {
            HStack(spacing: Spacing.xs) {
                Image(icon: .repeatArrows).iconFont(13, weight: .semibold).accessibilityHidden(true)
                planTitle(plan)
                    .font(Typography.metaStrong)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Image(icon: .forward)
                    .iconFont(11, weight: .semibold)
                    .flipsForRightToLeftLayoutDirection(true)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Palette.sageText)
            .padding(.horizontal, Spacing.row)
            .padding(.vertical, Spacing.xs)
            .background(Palette.sageWash, in: Capsule())
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("appointment.sessionPlanRow")
    }

    /// "Legs, session 3 of 6" for a visit booked into the plan; "Legs: next is session 3 of 6" for the plan she is in
    /// when this visit is not one of its sessions.
    private func planTitle(_ plan: PreVisitChecklist.Plan) -> Text {
        let name = plan.name
        let total = plan.progress.totalSessions
        if plan.isThisVisitsPlan, let session = plan.thisVisitsSession ?? plan.progress.currentSessionNumber {
            return Text(spoken: LocalizedStringResource(
                "appointment.plan.progress", defaultValue: "\(name), session \(session) of \(total)"
            ), locale: locale)
        }
        guard let next = plan.progress.currentSessionNumber else {
            return Text(spoken: LocalizedStringResource(
                "appointment.plan.finished", defaultValue: "\(name): all sessions done"
            ), locale: locale)
        }
        return Text(spoken: LocalizedStringResource(
            "appointment.plan.next", defaultValue: "\(name): next is session \(next) of \(total)"
        ), locale: locale)
    }
}
