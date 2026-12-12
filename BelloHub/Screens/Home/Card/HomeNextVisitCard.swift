//
//  HomeNextVisitCard.swift
//  BelloHub
//

import SwiftUI

/// The one hero card of Home (D162): the visit that is happening or comes next. When, the time, who and what, chips
/// only when there is something to say, and what to read before it. A tap opens the visit; what she does next is in
/// the round actions under it (`HomeActionRow`). At the accessibility sizes there is no card and no face: the words
/// stand on the mist, because the card's insets take the width a long word needs.
struct HomeNextVisitCard: View {
    let moment: HomeMoment
    let visit: AgendaDigest.Visit
    let formatters: Formatters
    let now: Date
    /// What to read before it (`BeforeVisitSummary`); nil until read, and then the card shows no line.
    var summary: BeforeVisitSummary?
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isOnHero: Bool { !dynamicTypeSize.isAccessibilitySize }
    private var ink: Color { isOnHero ? HeroPalette.ink : Palette.ink }
    private var ink2: Color { isOnHero ? HeroPalette.ink2 : Palette.ink2 }

    private var appointment: Appointment { visit.appointment }

    var body: some View {
        Group {
            if isOnHero {
                HeroCard(isAnimated: true, padding: Spacing.gutter) { content }
            } else {
                VStack(spacing: Spacing.row) {
                    content
                    Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true)
                }
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            NavigationLink(value: AgendaRoute.appointment(id: appointment.id)) {
                VStack(alignment: .leading, spacing: Spacing.row) {
                    when
                    who
                    chips
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("home.next.client")
            .rotorStop(HomeRotorEntries.stopID(appointment.id))
            if let summary {
                HomeNextVisitSummary(
                    appointmentID: appointment.id, summary: summary, note: appointment.privateNote,
                    showsLastTime: moment.showsLastTime,
                    isOnHero: isOnHero, formatters: formatters
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // On the words, not on the card: the glows of its surface are wider than it, and the group's frame would cover
        // the round actions under it.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.next")
    }

    // MARK: - Parts

    private var when: some View {
        VStack(alignment: .leading, spacing: 0) {
            label
                .font(Typography.metaStrong)
                .foregroundStyle(ink2)
                .fixedSize(horizontal: false, vertical: true)
                .motionNumber(moment.minutesUntil, countsDown: true)
            Text(verbatim: formatters.time(appointment.startsAt))
                .font(isOnHero ? Typography.moment : Typography.title)
                .foregroundStyle(ink)
                .motionNumber(appointment.startsAt)
        }
        .multilineTextAlignment(.leading)
    }

    private var label: Text {
        if moment.isInProgress { return Text("home.next.now") }
        if moment.isToday {
            let wait = formatters.duration(minutes: moment.minutesUntil)
            let spokenWait = formatters.spokenDuration(minutes: moment.minutesUntil)
            let visible = LocalizedStringResource("home.next.in", defaultValue: "Next up · in \(wait)")
            let spoken = LocalizedStringResource("home.next.in", defaultValue: "Next up · in \(spokenWait)")
            return Text(
                verbatim: visible.resolved(in: locale), spokenAs: [spoken.resolved(in: locale)], locale: locale
            )
        }
        if isTomorrow {
            let day = formatters.weekdayName(formatters.calendar.component(.weekday, from: appointment.startsAt))
            return Text(
                spoken: LocalizedStringResource("home.next.tomorrow", defaultValue: "Tomorrow, \(day)"), locale: locale
            )
        }
        let day = formatters.weekdayDayMonth(appointment.startsAt)
        return Text(spoken: LocalizedStringResource("home.next.on", defaultValue: "Next up · \(day)"), locale: locale)
    }

    private var isTomorrow: Bool {
        formatters.calendar.date(byAdding: .day, value: 1, to: now)
            .map { formatters.calendar.isDate($0, inSameDayAs: appointment.startsAt) } ?? false
    }

    private var who: some View {
        HStack(spacing: Spacing.row) {
            if isOnHero { PhotoAvatar(name: visit.clientName, ownerID: appointment.clientID, size: 60) }
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: visit.clientName)
                    .font(Typography.emphasis)
                    .foregroundStyle(ink)
                Text(
                    verbatim: "\(appointment.serviceName) · \(formatters.minutes(appointment.totalMinutes))",
                    spokenAs: [appointment.serviceName, formatters.spokenDuration(minutes: appointment.totalMinutes)],
                    locale: locale
                )
                    .font(Typography.meta)
                    .foregroundStyle(ink2)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(icon: .forward)
                .iconFont(14, weight: .semibold)
                .foregroundStyle(ink2)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private var chips: some View {
        let showsStatus = HomeVisitChips.showsStatus(appointment.status)
        if moment.isInProgress || showsStatus || appointment.isHomeVisit {
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
                if moment.isInProgress { untilChip }
                // A confirmed visit is the normal one, so it says nothing.
                if showsStatus { AppointmentStatusChip(status: appointment.status) }
                if appointment.isHomeVisit { HomeVisitChip() }
            }
        }
    }

    /// "until 17:30": not a status, so it is a quiet capsule of the hero and not a `StatusChip`.
    private var untilChip: some View {
        let end = BidiIsolate.wrapLeftToRight(formatters.time(appointment.endsAt))
        return Text(
            spoken: LocalizedStringResource("home.next.until", defaultValue: "until \(end)"), locale: locale
        )
            .font(Typography.caption)
            .foregroundStyle(ink)
            .padding(.horizontal, Spacing.row)
            .frame(minHeight: 26)
            .background(isOnHero ? HeroPalette.raised : Palette.neutralWash, in: Capsule())
            .overlay { if isOnHero { Capsule().strokeBorder(HeroPalette.raisedEdge, lineWidth: 1) } }
    }
}
