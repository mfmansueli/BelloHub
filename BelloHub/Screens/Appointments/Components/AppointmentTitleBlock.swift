//
//  AppointmentTitleBlock.swift
//  BelloHub
//

import SwiftUI

/// The visit under the client header (D127, the prototype's "Atendimento" top): the day and time, the service as the
/// title, the chips (status, home visit, late) and, when the client is in a treatment plan, the plan's chip, which
/// opens the plan. The plan chip replaced the plan rows of the appointment and of Before you start.
struct AppointmentTitleBlock: View {
    let appointment: Appointment
    let clientID: UUID
    let plan: PreVisitChecklist.Plan?
    let formatters: Formatters
    let now: Date
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(spoken: formatters.visitWhen(
                appointment, now: now, today: LocalizedStringResource("appointment.today").resolved(in: locale),
                tomorrow: LocalizedStringResource("appointment.tomorrow").resolved(in: locale)
            ), locale: locale)
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("appointment.when")
            Text(
                verbatim: appointment.serviceName,
                spokenAs: [appointment.serviceName, formatters.spokenDuration(minutes: appointment.totalMinutes)],
                locale: locale
            )
            .font(Typography.title)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("appointment.service")
            FlowLayout(spacing: Spacing.row, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                AppointmentStatusChip(status: appointment.status)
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
        .frame(maxWidth: .infinity, alignment: .leading)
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
