//
//  HabitsCard.swift
//  BelloHub
//

import SwiftUI

/// "Habits": what the professional's own history says about this client, in neutral words (D13). Private to her, and
/// labelled so. Every number comes from `HabitsCalculator`; a row whose value is not known yet is left out. With
/// no-shows, that row opens their history (4.11, CLI-07).
struct HabitsCard: View {
    let habits: ClientHabits
    let source: ClientSource
    var clientID: UUID?
    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            row("clientProfile.habits.visits", value: Text(verbatim: habits.visits.formatted(.number.locale(locale))))
            row("clientProfile.habits.cancelled", value: count(habits.cancelled))
            if let clientID, habits.noShows > 0 {
                NavigationLink(value: AgendaRoute.noShowHistory(clientID: clientID)) {
                    HStack(spacing: Spacing.sm) {
                        row("clientProfile.habits.noShows", value: count(habits.noShows))
                        Image(icon: .forward)
                            .iconFont(13, weight: .semibold)
                            .foregroundStyle(Palette.ink2)
                            .padding(.trailing, Spacing.md)
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("clientProfile.habits.noShowsLink")
            } else {
                row("clientProfile.habits.noShows", value: count(habits.noShows))
            }
            row("clientProfile.habits.lateCancellations", value: count(habits.lateCancellations))
            if let weeks = habits.returnsEveryWeeks {
                row("clientProfile.habits.comesBack", value: Text(LocalizedStringResource(
                    "clientProfile.habits.everyWeeks", defaultValue: "Every ~\(weeks) weeks"
                ).localized(in: locale)))
            }
            if let period = habits.usualPeriod {
                row("clientProfile.habits.usuallyBooks", value: Text(period.title))
            }
            if let service = habits.mostBookedService {
                row("clientProfile.habits.mostBooked", value: Text(verbatim: service))
            }
            row("clientProfile.habits.foundYouVia", value: Text(source.title))
        }
        .accessibilityIdentifier("clientProfile.habits")
    }

    private func count(_ value: Int) -> Text {
        Text(verbatim: value.formatted(.number.locale(locale)))
    }

    /// Label and value side by side only while both fit whole; otherwise the value under its label (ROW-1): the
    /// usual service or "Every ~6 weeks" squeezed the label at the default size.
    private func row(_ label: LocalizedStringKey, value: Text) -> some View {
        LabelValueLayout(spacing: Spacing.md) {
            labelText(label)
            valueText(value)
        }
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .accessibilityElement(children: .combine)
    }

    private func labelText(_ label: LocalizedStringKey) -> some View {
        Text(label).font(Typography.body).foregroundStyle(Palette.ink2)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func valueText(_ value: Text) -> some View {
        value.font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}
