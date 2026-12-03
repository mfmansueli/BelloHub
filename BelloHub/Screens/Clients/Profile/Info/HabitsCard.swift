//
//  HabitsCard.swift
//  BelloHub
//

import SwiftUI

/// "Habits": what the professional's own history says about this client, in neutral words (D13), folded in one row that
/// says the two that matter (A2). Private to her, and labelled so once open. Every number comes from
/// `HabitsCalculator`; a row whose value is not known yet is left out. With no-shows, that row opens their history
/// (4.11, CLI-07).
struct HabitsCard: View {
    let habits: ClientHabits
    let source: ClientSource
    var clientID: UUID?
    @State private var isOpen = false
    @Environment(\.locale) private var locale

    init(habits: ClientHabits, source: ClientSource, clientID: UUID? = nil, isOpen: Bool = false) {
        self.habits = habits
        self.source = source
        self.clientID = clientID
        _isOpen = State(initialValue: isOpen)
    }

    var body: some View {
        DisclosureGroup(isExpanded: $isOpen) {
            VStack(alignment: .leading, spacing: 0) {
                rows
                FooterNote(text: "clientProfile.habits.private")
                    .padding(.vertical, Spacing.sm)
            }
        } label: {
            ListRowContent(title: Text("clientProfile.habits.title"), titleIsHeader: true) {
                Text(spoken: HabitsSummary.text(habits, locale: locale), locale: locale)
            }
            .frame(minHeight: Spacing.touchTarget)
            .accessibilityIdentifier("clientProfile.habits.toggle")
        }
        .tint(Palette.ink2)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .belloCard()
        .accessibilityIdentifier("clientProfile.habits")
    }

    @ViewBuilder
    private var rows: some View {
        row("clientProfile.habits.visits", value: Text(verbatim: habits.visits.formatted(.number.locale(locale))))
        row("clientProfile.habits.cancelled", value: count(habits.cancelled))
        if let clientID, habits.noShows > 0 {
            NavigationLink(value: AgendaRoute.noShowHistory(clientID: clientID)) {
                HStack(spacing: Spacing.sm) {
                    row("clientProfile.habits.noShows", value: count(habits.noShows))
                    Image(icon: .forward)
                        .iconFont(13, weight: .semibold)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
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

    private func count(_ value: Int) -> Text {
        Text(verbatim: value.formatted(.number.locale(locale)))
    }

    /// One figure on the shared row (D139a).
    private func row(_ label: LocalizedStringKey, value: Text) -> some View {
        LabeledValueRow(label, placement: .inset) { value }
    }
}
