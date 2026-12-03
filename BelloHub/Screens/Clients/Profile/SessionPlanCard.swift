//
//  SessionPlanCard.swift
//  BelloHub
//

import SwiftUI

/// One treatment plan on the client's record ("Legs, spring · Session 3 of 6 · every 4 weeks"). Tapping opens the plan
/// (4.8), where she books the next session, edits, finishes or stops it.
struct SessionPlanCard: View {
    let entry: ClientProfileSnapshot.PlanEntry
    let formatters: Formatters
    let onOpen: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: Spacing.row) {
                Image(icon: .repeatArrows)
                    .iconFont(17, weight: .medium)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: entry.plan.title)
                        .font(Typography.bodyStrong)
                        .multilineTextAlignment(.leading)
                    Text(spoken: progress, locale: locale)
                        .font(Typography.meta)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: Spacing.sm)
                Image(icon: .forward)
                    .iconFont(13, weight: .semibold)
                    .flipsForRightToLeftLayoutDirection(true)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Palette.sageText)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .background(Palette.sageWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientProfile.plan.openHint"))
        .accessibilityIdentifier("clientProfile.plan.\(entry.plan.id.uuidString)")
    }

    private var progress: LocalizedStringResource {
        let total = entry.progress.totalSessions
        guard let session = entry.progress.currentSessionNumber else {
            return LocalizedStringResource(
                "clientProfile.plan.allDone", defaultValue: "All \(total) sessions done"
            ).localized(in: locale)
        }
        let every = formatters.weeks(entry.plan.intervalWeeks)
        return LocalizedStringResource(
            "clientProfile.plan.progress", defaultValue: "Session \(session) of \(total) · every \(every)"
        ).localized(in: locale)
    }
}
