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

    /// A chip that is a link: it stays chip-sized, the tap area is 44 pt high. A plan whose words do not fit on one
    /// line takes the whole width: a chip as wide as its own wrapped words was measured with fewer lines than it drew,
    /// and ran over the chips above it.
    private func planChip(_ plan: PreVisitChecklist.Plan) -> some View {
        NavigationLink(value: AgendaRoute.sessionPlan(clientID: clientID, planID: plan.planID)) {
            ViewThatFits(in: .horizontal) {
                planLabel(plan, wraps: false)
                planLabel(plan, wraps: true)
            }
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("appointment.sessionPlanRow")
    }

    private func planLabel(_ plan: PreVisitChecklist.Plan, wraps: Bool) -> some View {
        HStack(spacing: Spacing.xs) {
            Image(icon: .repeatArrows).iconFont(13, weight: .semibold).accessibilityHidden(true)
            planTitle(plan)
                .font(Typography.metaStrong)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: !wraps, vertical: true)
                .frame(maxWidth: wraps ? .infinity : nil, alignment: .leading)
            Image(icon: .forward)
                .iconFont(11, weight: .semibold)
                .flipsForRightToLeftLayoutDirection(true)
                .accessibilityHidden(true)
        }
        .foregroundStyle(Palette.sageText)
        .padding(.horizontal, Spacing.row)
        .padding(.vertical, Spacing.xs)
        .background(Palette.sageWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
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
