//
//  SessionPlanTimelineCard.swift
//  BelloHub
//

import SwiftUI

/// The plan's sessions in order (4.8): done with the visit's day, booked with its time, the next one to book and the
/// later ones on the day the plan's interval gives. Sessions done before the plan have no day.
struct SessionPlanTimelineCard: View {
    let progress: SessionPlanProgress
    let formatters: Formatters
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text("sessionPlan.timeline").font(Typography.section).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Spacing.sm)
                Text(summary).font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("sessionPlan.summary")
            }
            VStack(spacing: 0) {
                ForEach(Array(progress.steps.enumerated()), id: \.element.number) { index, step in
                    if index > 0 {
                        Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true)
                    }
                    row(step)
                }
            }
            .padding(.horizontal, Spacing.md)
            .belloCard(cornerRadius: Radius.tile)
        }
        // A container, so the heading, the summary and each step keep their own identifiers.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("sessionPlan.timeline")
    }

    /// "2 of 6 done".
    private var summary: String {
        let done = progress.completedSessions
        let total = progress.totalSessions
        return LocalizedStringResource(
            "sessionPlan.progress", defaultValue: "\(done) of \(total) done"
        ).resolved(in: locale)
    }

    private func row(_ step: SessionPlanProgress.Step) -> some View {
        HStack(spacing: Spacing.row) {
            Image(icon: icon(of: step.state))
                .iconFont(14, weight: .semibold)
                .foregroundStyle(color(of: step.state))
                .iconFrame(width: 24)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(spoken: LocalizedStringResource(
                    "sessionPlan.step", defaultValue: "Session \(step.number)"
                ), locale: locale)
                    .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                detail(step).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            Spacer(minLength: Spacing.sm)
            Text(label(of: step.state)).font(Typography.metaStrong).foregroundStyle(color(of: step.state))
        }
        .padding(.vertical, Spacing.row)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("sessionPlan.step.\(step.number)")
    }

    /// The visit's day, the booked time, or "around" the suggested day: a suggestion is never a date she set.
    private func detail(_ step: SessionPlanProgress.Step) -> Text {
        guard let date = step.date else { return Text("sessionPlan.step.before") }
        switch step.state {
        case .done: return Text(verbatim: formatters.shortDate(date))
        case .booked: return Text(verbatim: "\(formatters.shortDate(date)), \(formatters.time(date))")
        case .current, .upcoming:
            let day = formatters.shortDate(date)
            return Text(spoken: LocalizedStringResource(
                "sessionPlan.step.around", defaultValue: "Around \(day)"
            ), locale: locale)
        }
    }

    private func icon(of state: SessionStepState) -> Icon {
        switch state {
        case .done: .check
        case .booked: .calendar
        case .current, .upcoming: .clock
        }
    }

    private func color(of state: SessionStepState) -> Color {
        switch state {
        case .done, .booked: Palette.sageText
        case .current: Palette.roseText
        case .upcoming: Palette.ink2
        }
    }

    private func label(of state: SessionStepState) -> LocalizedStringKey {
        switch state {
        case .done: "sessionPlan.state.done"
        case .booked: "sessionPlan.state.booked"
        case .current: "sessionPlan.state.current"
        case .upcoming: "sessionPlan.state.upcoming"
        }
    }
}
