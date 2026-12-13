//
//  SessionPlanTimeline.swift
//  BelloHub
//

import SwiftUI

/// The plan's sessions in order (4.8, CV-SO7) as a line of dots (D163), not a card: done with the visit's day, booked
/// with its time, the next one to book and the later ones on the day the plan's interval gives. Sessions done before
/// the plan have no day. "Book session n" is an action of the line, under the session it books, not a bar at the
/// bottom.
struct SessionPlanTimeline: View {
    let progress: SessionPlanProgress
    let formatters: Formatters
    /// The session "Book session n" books, when the plan is saved and one is due; nil hides the action.
    var bookable: Int?
    var onBook: () -> Void = {}
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(
                "sessionPlan.timeline", trailing: .note(Text(summary), identifier: "sessionPlan.summary"),
                placement: .inline
            )
            VStack(alignment: .leading, spacing: 0) {
                ForEach(progress.steps, id: \.number) { step in
                    TimelineRow(dot: dot(of: step.state), isLast: step.number == progress.steps.last?.number) {
                        content(step)
                    }
                }
            }
            .padding(.top, Spacing.xs)
        }
        // A container, so the heading, the summary, each step and the action keep their own identifiers.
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

    private func content(_ step: SessionPlanProgress.Step) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(spoken: LocalizedStringResource(
                    "sessionPlan.step", defaultValue: "Session \(step.number)"
                ), locale: locale)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                // The state's word after the day, on the line under the session (ROW-1).
                Text(spoken: "\(detail(step)) · \(label(of: step.state).resolved(in: locale))", locale: locale)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("sessionPlan.step.\(step.number)")
            if step.number == bookable {
                Button(action: onBook) {
                    Text(spoken: LocalizedStringResource(
                        "sessionPlan.book", defaultValue: "Book session \(step.number)"
                    ), locale: locale)
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.roseText)
                    .frame(minHeight: Spacing.touchTarget, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("sessionPlan.bookButton")
            }
        }
    }

    /// The visit's day, the booked time, or "around" the suggested day: a suggestion is never a date she set.
    private func detail(_ step: SessionPlanProgress.Step) -> String {
        guard let date = step.date else {
            return LocalizedStringResource("sessionPlan.step.before").resolved(in: locale)
        }
        switch step.state {
        case .done: return formatters.shortDate(date)
        case .booked: return "\(formatters.shortDate(date)), \(formatters.time(date))"
        case .current, .upcoming:
            let day = formatters.shortDate(date)
            return LocalizedStringResource(
                "sessionPlan.step.around", defaultValue: "Around \(day)"
            ).resolved(in: locale)
        }
    }

    /// Done and booked are filled, the next one is open, the later ones are hollow (the canvas's line of steps).
    private func dot(of state: SessionStepState) -> TimelineDot {
        switch state {
        case .done, .booked: .area(.agenda)
        case .current: .open
        case .upcoming: .hollow
        }
    }

    private func label(of state: SessionStepState) -> LocalizedStringResource {
        switch state {
        case .done: "sessionPlan.state.done"
        case .booked: "sessionPlan.state.booked"
        case .current: "sessionPlan.state.current"
        case .upcoming: "sessionPlan.state.upcoming"
        }
    }
}
