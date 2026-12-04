//
//  AppointmentChips.swift
//  BelloHub
//

import SwiftUI

/// What is not normal about a visit, as pills: how it stands unless it is confirmed, at the client's, late; "First
/// visit" as quiet words (D160); and the treatment plan it counts for, which is a link. Nothing at all for a confirmed
/// visit with none of these.
struct AppointmentChips: View {
    let appointment: Appointment
    let isFirstVisit: Bool
    let clientID: UUID
    let plan: PreVisitChecklist.Plan?
    let formatters: Formatters
    @Environment(\.locale) private var locale

    private var showsFirstVisit: Bool { isFirstVisit && appointment.status == .confirmed }

    private var showsStatus: Bool { appointment.status != .confirmed }

    private var late: Int? {
        guard let late = appointment.lateByMinutes, late > 0, appointment.status.holdsTime else { return nil }
        return late
    }

    var body: some View {
        if showsFirstVisit || showsStatus || appointment.isHomeVisit || late != nil || plan != nil {
            VStack(alignment: .leading, spacing: 0) {
                if showsFirstVisit {
                    Text("clients.badge.new")
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("appointment.firstVisitChip")
                }
                pills
                if let plan { planChip(plan) }
            }
        }
    }

    @ViewBuilder
    private var pills: some View {
        if showsStatus || appointment.isHomeVisit || late != nil {
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                if showsStatus { AppointmentStatusChip(status: appointment.status) }
                if appointment.isHomeVisit { HomeVisitChip() }
                if let late {
                    HStack(spacing: Spacing.sm) {
                        StatusChip(label: "appointment.late.chip", style: StatusPalette.pending)
                        Text(verbatim: formatters.minutes(late)).font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("appointment.lateChip")
                }
            }
            .padding(.top, showsFirstVisit ? Spacing.xs : 0)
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
            Image(icon: .layers).iconFont(13, weight: .semibold).accessibilityHidden(true)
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
