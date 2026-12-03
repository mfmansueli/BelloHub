//
//  HomeNextVisitCard.swift
//  BelloHub
//

import SwiftUI

/// The one hero card of Home: the visit that is happening or comes next (9A), with the time, who and what, what to
/// read before it, a chip only when there is something to say (not confirmed, at the client's), and what she does
/// next: open the visit (one full-width button; the appointment screen holds everything to know before she starts
/// since D127 deleted Before you start), tell the client she is late (the link under it, today only).
struct HomeNextVisitCard: View {
    let digest: AgendaDigest
    let visit: AgendaDigest.Visit
    let formatters: Formatters
    let onRunningLate: () -> Void
    /// The visit is today (`AgendaDigest.nextIsToday`): being late for a visit days away is not news yet.
    var showsRunningLate = true
    /// What to read before it (`BeforeVisitSummary`); nil until read, and then the card shows no line.
    var summary: BeforeVisitSummary?
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var appointment: Appointment { visit.appointment }
    private var clientName: String { visit.clientName }
    private var firstName: String { visit.client?.firstName ?? clientName }

    var body: some View {
        HeroCard(isAnimated: true, padding: Spacing.gutter) {
            VStack(alignment: .leading, spacing: Spacing.row) {
                header
                clientRow
                if appointment.status != .confirmed || appointment.isHomeVisit {
                    FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
                        if appointment.status != .confirmed { AppointmentStatusChip(status: appointment.status) }
                        if appointment.isHomeVisit { HomeVisitChip() }
                    }
                }
                if !summaryLines.isEmpty { beforeVisit }
                actions
                if showsRunningLate, visit.client != nil {
                    Button(action: onRunningLate) {
                        Text(spoken: LocalizedStringResource(
                            "home.next.runningLate", defaultValue: "Running late? Tell \(firstName)"
                        ), locale: locale)
                            .font(Typography.metaStrong)
                            .foregroundStyle(HeroPalette.ink)
                            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
                    }
                    .accessibilityIdentifier("home.next.runningLate")
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.next")
    }

    // MARK: - Parts

    /// "Next up · in 25 min" and the time on one line only while both fit whole; otherwise the time under it (ROW-1).
    private var header: some View {
        LabelValueLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
            label
                .font(Typography.metaStrong)
                .foregroundStyle(HeroPalette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .motionNumber(digest.minutesUntilNext, countsDown: true)
                .accessibilityIdentifier("home.next.when")
            Text(verbatim: formatters.time(appointment.startsAt))
                .font(Typography.title)
                .foregroundStyle(HeroPalette.ink)
                .motionNumber(appointment.startsAt)
                .accessibilityIdentifier("home.next.time")
        }
    }

    private var label: Text {
        if digest.nextIsInProgress { return Text("home.next.now") }
        if digest.nextIsToday {
            let wait = formatters.duration(minutes: digest.minutesUntilNext)
            let spokenWait = formatters.spokenDuration(minutes: digest.minutesUntilNext)
            let visible = LocalizedStringResource("home.next.in", defaultValue: "Next up · in \(wait)")
            let spoken = LocalizedStringResource("home.next.in", defaultValue: "Next up · in \(spokenWait)")
            return Text(
                verbatim: visible.resolved(in: locale), spokenAs: [spoken.resolved(in: locale)], locale: locale
            )
        }
        let day = formatters.weekdayDayMonth(appointment.startsAt)
        return Text(spoken: LocalizedStringResource("home.next.on", defaultValue: "Next up · \(day)"), locale: locale)
    }

    /// Who and what; it opens the client's record, as drawn (9A).
    @ViewBuilder
    private var clientRow: some View {
        if visit.client == nil {
            clientWords
        } else {
            NavigationLink(value: AgendaRoute.clientRecord(clientID: appointment.clientID)) { clientWords }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("home.next.client")
                .rotorStop(HomeRotorEntries.stopID(appointment.id))
        }
    }

    private var clientWords: some View {
        HStack(spacing: Spacing.row) {
            // 68 pt, as drawn: the one hero card shows her client's face clearly (PHOTO-1).
            PhotoAvatar(name: clientName, ownerID: appointment.clientID, size: 68)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: clientName)
                    .font(Typography.emphasis)
                    .foregroundStyle(HeroPalette.ink)
                    .multilineTextAlignment(.leading)
                Text(
                    verbatim: "\(appointment.serviceName) · \(formatters.minutes(appointment.totalMinutes))",
                    spokenAs: [appointment.serviceName, formatters.spokenDuration(minutes: appointment.totalMinutes)],
                    locale: locale
                )
                    .font(Typography.meta)
                    .foregroundStyle(HeroPalette.ink2)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Two lines of what is important or to remember (allergies always whole), then one about the last time (9A).
    private var summaryLines: [String] { (summary?.brief(limit: 2, in: locale) ?? []) + [lastLine].compactMap(\.self) }

    private var lastLine: String? {
        summary?.lastWords(in: locale, list: formatters.list).map {
            LocalizedStringResource("beforeVisit.lastTime.words", defaultValue: "Last time: \($0)").resolved(in: locale)
        }
    }

    /// Opens the visit, where the summary is whole.
    private var beforeVisit: some View {
        let lines = summaryLines
        return NavigationLink(value: AgendaRoute.appointment(id: appointment.id)) {
            summaryLayout {
                Image(icon: summary?.startsWithAlert == true ? .alert : .user)
                    .iconFont(15, weight: .semibold)
                    .foregroundStyle(alertInk)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                        let isLast = index == lines.count - 1 && lastLine != nil
                        Text(spoken: line, locale: locale)
                            .font(isLast ? Typography.meta : Typography.metaStrong)
                            .foregroundStyle(isLast ? HeroPalette.ink2 : alertInk)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Spacing.row)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .background(HeroPalette.raised, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("home.next.summary")
    }

    /// At the accessibility sizes the icon goes over the words, as in `InlineNotice`: beside them it takes the width a
    /// long word needs ("Sensibilidades").
    private var summaryLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.sm))
    }

    private var alertInk: Color { summary?.startsWithAlert == true ? HeroPalette.alert : HeroPalette.ink }

    /// A full-width white button (9A); the one way into the visit since D127.
    private var actions: some View {
        NavigationLink(value: AgendaRoute.appointment(id: appointment.id)) { Text("home.next.open") }
            .buttonStyle(.belloOnHeroPrimary)
            .accessibilityIdentifier("home.next.open")
    }
}
