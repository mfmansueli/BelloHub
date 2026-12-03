//
//  RecordTimelineLine.swift
//  BelloHub
//

import SwiftUI

/// One line of the record's single History (D128): the kind's tile in its own column, then the line's card. Visits,
/// pending records, bookings that did not happen and reactions keep the cards they always had (photos, "Fill in",
/// reactions logged); check-ins, health forms, answers and links are `RecordEventCard`s. At the accessibility sizes
/// the column goes and the card takes the width.
struct RecordTimelineLine: View {
    let item: RecordTimelineItem
    let formatters: Formatters
    let now: Date
    let actions: RecordTimelineActions
    let loadThumbnail: (Photo) async -> Data?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            if !dynamicTypeSize.isAccessibilitySize {
                IconTile(icon: tile.icon, tint: tile.tint, side: IconTile.compactSide)
                    .padding(.top, Spacing.sm)
            }
            card
        }
    }

    // MARK: - Cards

    @ViewBuilder
    private var card: some View {
        switch item.content {
        case .visit(let visit):
            VisitTimelineCard(visit: visit, formatters: formatters, now: now, loadThumbnail: loadThumbnail,
                              onOpen: { actions.openVisit(visit) })
        case .pendingRecord(let appointment):
            TimelineBookingRow(appointment: appointment, formatters: formatters, now: now,
                               onRecord: { actions.fillPending(appointment) }, showsIcon: false)
        case .notHeld(let appointment):
            TimelineBookingRow(appointment: appointment, formatters: formatters, now: now, showsIcon: false)
        case .incident(let incident):
            IncidentRow(incident: incident, formatters: formatters, onOpen: { actions.openIncident(incident) })
                .belloCard(cornerRadius: Radius.tile)
        case .checkin(let checkin):
            RecordEventCard(
                kindAndDay: kindAndDay("clientRecord.timeline.kind.checkin", checkin.sentAt),
                title: Text(checkin.feeling.title), detail: quoted(checkin.note) ?? noComment, chip: nil,
                identifier: "clientRecord.timeline.checkin.\(checkin.id.uuidString)",
                hint: checkin.recordID == nil ? nil : "clientRecord.visit.openHint",
                onOpen: checkin.recordID.map { recordID in { actions.openRecord(recordID) } }
            )
        case .waitingCheckin(let id, let feeling, let note, let sentAt):
            RecordEventCard(
                kindAndDay: kindAndDay("clientRecord.timeline.kind.checkin", sentAt),
                title: Text(feeling.title), detail: quoted(note) ?? noComment, chip: .toSee,
                identifier: "clientRecord.timeline.waitingCheckin.\(id)",
                hint: "clientRecord.timeline.waitingCheckin.hint", onOpen: { actions.openMailboxItem(id) }
            )
        case .healthForm(let form):
            RecordEventCard(
                kindAndDay: kindAndDay("clientRecord.timeline.kind.healthForm", item.date == .distantPast ? nil
                                       : item.date),
                title: Text("clientRecord.timeline.healthForm.title"), detail: formDetail(form),
                chip: item.isNew ? .toSee : nil,
                identifier: "clientRecord.timeline.healthForm.\(form.id.uuidString)",
                hint: "clientRecord.documents.healthForm.openHint", onOpen: { actions.openHealthForm(form.id) }
            )
        case .formAnswer(let answer):
            RecordEventCard(
                kindAndDay: kindAndDay("clientRecord.timeline.kind.answer", answer.at),
                title: Text(verbatim: answer.formTitle), detail: answerDetail(answer),
                chip: item.isNew ? .toReview : (answer.isReviewed ? .reviewed : nil),
                identifier: "clientRecord.timeline.answer.\(answer.id.uuidString)",
                onOpen: actions.openAnswer.map { open in { open(answer.id) } }
            )
        case .formLink(let link):
            RecordEventCard(
                kindAndDay: kindAndDay("clientRecord.timeline.kind.form", link.at),
                title: Text(verbatim: link.formTitle), detail: linkDetail(link), chip: nil,
                identifier: "clientRecord.timeline.link.\(link.id)",
                onOpen: actions.openLink.map { open in { open(link.id) } }
            )
        }
    }

    // MARK: - Words

    /// "Dec 2 · Check-in": the day in the record's short form, then the word for what the line is (14B).
    private func kindAndDay(_ kind: LocalizedStringResource, _ date: Date?) -> String {
        let name = kind.resolved(in: locale)
        guard let date else { return name }
        return "\(formatters.recentDate(date, now: now)) · \(name)"
    }

    private func quoted(_ note: String?) -> String? {
        note.map { "“\($0)”" }
    }

    private var noComment: String {
        LocalizedStringResource("clientRecord.timeline.checkin.noComment").resolved(in: locale)
    }

    private func formDetail(_ form: HealthForm) -> String {
        let who: LocalizedStringResource = form.filledBy == .client
            ? "clientRecord.documents.healthForm.byClient" : "clientRecord.documents.healthForm.byYou"
        let version = form.formVersion
        let versionText = LocalizedStringResource("clientRecord.timeline.version", defaultValue: "Version \(version)")
            .resolved(in: locale)
        return "\(who.resolved(in: locale)) · \(versionText)"
    }

    private func answerDetail(_ answer: ClientFormAnswerLine) -> String {
        let version = answer.version
        let versionText = LocalizedStringResource("clientRecord.timeline.version", defaultValue: "Version \(version)")
            .resolved(in: locale)
        guard let result = answer.result else { return versionText }
        return "\(versionText) · \(BidiIsolate.wrap(result))"
    }

    private func linkDetail(_ link: ClientFormLinkStatus) -> String {
        let state: LocalizedStringResource = link.isShared
            ? "clientRecord.link.shared" : "clientRecord.link.created"
        let waiting = LocalizedStringResource("clientRecord.timeline.link.noAnswer").resolved(in: locale)
        return "\(state.resolved(in: locale)) · \(waiting)"
    }

    // MARK: - Tile

    private var tile: (icon: Icon, tint: IconTile.Tint) {
        switch item.content {
        case .visit: (.calendar, .sage)
        case .pendingRecord: (.compose, .peach)
        case .notHeld: (.close, .neutral)
        case .incident: (.alert, .rose)
        case .checkin, .waitingCheckin: (.chat, .peach)
        case .healthForm: (.shield, .sage)
        case .formAnswer: (.document, .rose)
        case .formLink: (.link, .neutral)
        }
    }
}
