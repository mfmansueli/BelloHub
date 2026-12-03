//
//  ClientPlansSection.swift
//  BelloHub
//

import SwiftUI

/// The client's treatment plans on her record (D62-9): a card for each plan that runs (or has every session done), and
/// the finished or stopped ones folded under "Past plans". Nothing shows for a client with no plan; "New treatment
/// plan" is in the record's menu.
struct ClientPlansSection: View {
    let snapshot: ClientProfileSnapshot
    let formatters: Formatters
    let onOpen: (SessionPlan) -> Void
    @State private var showsPast = false
    @Environment(\.locale) private var locale

    var body: some View {
        if !snapshot.plans.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ForEach(snapshot.currentPlans) { entry in
                    SessionPlanCard(entry: entry, formatters: formatters) { onOpen(entry.plan) }
                }
                if !snapshot.pastPlans.isEmpty { past }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("clientProfile.plans")
        }
    }

    private var past: some View {
        DisclosureGroup(isExpanded: $showsPast) {
            VStack(spacing: 0) {
                ForEach(snapshot.pastPlans) { entry in pastRow(entry) }
            }
        } label: {
            ListRowContent(title: Text(LocalizedStringResource(
                "clientProfile.plans.past", defaultValue: "Past plans (\(snapshot.pastPlans.count))"
            ).localized(in: locale))) {
                if !showsPast, let newest = snapshot.pastPlans.first {
                    Text(spoken: ended(newest), locale: locale)
                }
            }
            .frame(minHeight: Spacing.touchTarget)
        }
        .tint(Palette.ink2)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .belloCard()
        .accessibilityIdentifier("clientProfile.plans.past")
    }

    private func pastRow(_ entry: ClientProfileSnapshot.PlanEntry) -> some View {
        Button { onOpen(entry.plan) } label: {
            HStack(spacing: Spacing.row) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: entry.plan.title).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text(spoken: ended(entry), locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                Spacer(minLength: Spacing.sm)
                Image(icon: .forward)
                    .iconFont(13, weight: .semibold)
                    .foregroundStyle(Palette.ink2)
                    .flipsForRightToLeftLayoutDirection(true)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("clientProfile.pastPlan.\(entry.plan.id.uuidString)")
    }

    /// "Finished · 4 of 6 done".
    private func ended(_ entry: ClientProfileSnapshot.PlanEntry) -> String {
        let how = (entry.plan.ending ?? .finished).title.resolved(in: locale)
        let done = entry.progress.completedSessions
        let total = entry.progress.totalSessions
        return LocalizedStringResource(
            "clientProfile.plans.pastLine", defaultValue: "\(how) · \(done) of \(total) done"
        ).resolved(in: locale)
    }
}
