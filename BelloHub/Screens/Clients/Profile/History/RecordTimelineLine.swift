//
//  RecordTimelineLine.swift
//  BelloHub
//

import SwiftUI

/// One line of the record's single History (D128, 14B). Every kind reads the same way (`RecordTimelineRow`): its tile,
/// the day and what it is, then what it says; a visit has its photos, a booking with no record its "Fill in".
struct RecordTimelineLine: View {
    let item: RecordTimelineItem
    let formatters: Formatters
    let now: Date
    let actions: RecordTimelineActions
    let loadThumbnail: (Photo) async -> Data?

    @Environment(\.locale) private var locale

    var body: some View {
        switch item.content {
        case .visit(let visit):
            VisitTimelineRow(icon: tile.icon, area: tile.area, visit: visit, formatters: formatters, now: now,
                             loadThumbnail: loadThumbnail, onOpen: { actions.openVisit(visit) })
        case .pendingRecord(let appointment):
            TimelineBookingRow(icon: tile.icon, area: tile.area, appointment: appointment, formatters: formatters,
                               now: now, onRecord: { actions.fillPending(appointment) })
        case .notHeld(let appointment):
            TimelineBookingRow(icon: tile.icon, area: tile.area, appointment: appointment, formatters: formatters,
                               now: now)
        case .incident(let incident):
            incidentRow(incident)
        case .checkin, .waitingCheckin:
            checkinRow
        case .healthForm(let form):
            event(
                day: dayAndKind("clientRecord.timeline.kind.healthForm", item.date == .distantPast ? nil : item.date),
                title: Text("clientRecord.timeline.healthForm.title"), detail: formDetail(form),
                chip: item.isNew ? .toSee : nil,
                identifier: "clientRecord.timeline.healthForm.\(form.id.uuidString)",
                hint: "clientRecord.documents.healthForm.openHint", onOpen: { actions.openHealthForm(form.id) }
            )
        case .formAnswer(let answer):
            event(
                day: dayAndKind("clientRecord.timeline.kind.answer", answer.at),
                title: Text(verbatim: answer.formTitle), detail: answerDetail(answer),
                chip: item.isNew ? .toReview : (answer.isReviewed ? .reviewed : nil),
                identifier: "clientRecord.timeline.answer.\(answer.id.uuidString)",
                onOpen: actions.openAnswer.map { open in { open(answer.id) } }
            )
        case .formLink(let link):
            event(
                day: dayAndKind("clientRecord.timeline.kind.form", link.at),
                title: Text(verbatim: link.formTitle), detail: linkDetail(link),
                identifier: "clientRecord.timeline.link.\(link.id)",
                onOpen: actions.openLink.map { open in { open(link.id) } }
            )
        case .change(let change, let firstName):
            changeRow(change, firstName: firstName)
        }
    }

    // MARK: - Rows

    private func event(
        day: String, title: Text, detail: String?, chip: RecordEventRow.Chip? = nil, identifier: String,
        hint: LocalizedStringKey? = nil, onOpen: (() -> Void)?
    ) -> some View {
        RecordEventRow(
            icon: tile.icon, area: tile.area, dayAndKind: day, title: title, detail: detail, chip: chip,
            identifier: identifier, hint: hint, onOpen: onOpen
        )
    }

    @ViewBuilder
    private var checkinRow: some View {
        switch item.content {
        case .checkin(let checkin):
            event(
                day: dayAndKind("clientRecord.timeline.kind.checkin", checkin.sentAt),
                title: Text(checkin.feeling.title), detail: quoted(checkin.note) ?? noComment,
                identifier: "clientRecord.timeline.checkin.\(checkin.id.uuidString)",
                hint: checkin.recordID == nil ? nil : "clientRecord.visit.openHint",
                onOpen: checkin.recordID.map { recordID in { actions.openRecord(recordID) } }
            )
        case .waitingCheckin(let id, let feeling, let note, let sentAt):
            event(
                day: dayAndKind("clientRecord.timeline.kind.checkin", sentAt),
                title: Text(feeling.title), detail: quoted(note) ?? noComment, chip: .toSee,
                identifier: "clientRecord.timeline.waitingCheckin.\(id)",
                hint: "clientRecord.timeline.waitingCheckin.hint", onOpen: { actions.openMailboxItem(id) }
            )
        default:
            EmptyView()
        }
    }

    private func incidentRow(_ incident: Incident) -> some View {
        RecordTimelineRow(
            icon: tile.icon, area: tile.area,
            heading: dayAndKind("clientRecord.timeline.kind.reaction", incident.occurredAt),
            identifier: "recordHistory.incident.\(incident.id.uuidString)", hint: "incident.row.openHint",
            onOpen: { actions.openIncident(incident) }, details: {
                if let symptoms = incident.symptoms { Text(verbatim: symptoms).foregroundStyle(Palette.ink) }
                let more = [incident.area, incident.actionTaken].compactMap { $0 }
                if !more.isEmpty { Text(verbatim: more.joined(separator: " · ")) }
            }, badges: {
                IncidentSeverityChip(severity: incident.severity)
                if incident.needsFollowUp {
                    StatusChip(label: "incident.followUp.pending", style: StatusPalette.pending)
                }
            }
        )
    }

    /// The sentence is the row's, not a day and a kind (board 7G): the day closes it. Opens what changed: About, or the
    /// later visit.
    private func changeRow(_ change: RecordChange, firstName: String) -> some View {
        RecordTimelineRow(
            icon: tile.icon, area: tile.area,
            heading: RecordChangeWording.title(change, firstName: firstName, locale: locale),
            identifier: "clientRecord.timeline.change.\(change.key)",
            label: Text(verbatim: RecordChangeWording.spoken(
                change, firstName: firstName, formatters: formatters, now: now
            )),
            onOpen: {
                if let visitID = change.visitID { actions.openRecord(visitID) } else { actions.openAbout(change.key) }
            }, details: {
                Text(verbatim: RecordChangeWording.detail(change, formatters: formatters, now: now))
            }, badges: {}
        )
    }

    // MARK: - Words

    /// "Dec 2 · Check-in": the day in the record's short form, then the word for what the line is (14B).
    private func dayAndKind(_ kind: LocalizedStringResource, _ date: Date?) -> String {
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
        return "\(who.resolved(in: locale)) · \(FormLinkWords.version(form.formVersion, locale: locale))"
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

    private var tile: (icon: Icon, area: IconTile.Area) {
        switch item.content {
        case .visit: (.calendar, .clients)
        case .pendingRecord: (.compose, .clients)
        case .notHeld: (.close, .agenda)
        case .incident: (.alert, .clients)
        case .checkin, .waitingCheckin: (.chat, .messages)
        case .healthForm: (.shield, .forms)
        case .formAnswer: (.document, .forms)
        case .formLink: (.link, .forms)
        case .change: (.user, .clients)
        }
    }
}
