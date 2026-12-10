//
//  RecordTimelineLine.swift
//  BelloHub
//

import SwiftUI

/// One line of the record's single History (D128, H2). Every kind reads the same way (`RecordTimelineRow`): its day,
/// the dot of its area, what it is, then what it says; a visit has its photos, a booking with no record its "Register".
struct RecordTimelineLine: View {
    let item: RecordTimelineItem
    let formatters: Formatters
    let now: Date
    var isLast = false
    let actions: RecordTimelineActions
    let loadThumbnail: (Photo) async -> Data?

    @Environment(\.locale) private var locale

    var body: some View {
        switch item.content {
        case .visit(let visit):
            VisitTimelineRow(visit: visit, formatters: formatters, now: now, isLast: isLast,
                             loadThumbnail: loadThumbnail, onOpen: { actions.openVisit(visit) })
        case .pendingRecord(let appointment):
            TimelineBookingRow(appointment: appointment, formatters: formatters, now: now, isLast: isLast,
                               onRecord: { actions.fillPending(appointment) })
        case .notHeld(let appointment):
            TimelineBookingRow(appointment: appointment, formatters: formatters, now: now, isLast: isLast)
        case .incident(let incident):
            incidentRow(incident)
        case .checkin, .waitingCheckin:
            checkinRow
        case .healthForm(let form):
            event(
                date: item.date == .distantPast ? nil : item.date,
                title: words("clientRecord.timeline.healthForm.title"), detail: formDetail(form),
                chip: item.isNew ? .toSee : nil,
                identifier: "clientRecord.timeline.healthForm.\(form.id.uuidString)",
                hint: "clientRecord.documents.healthForm.openHint", onOpen: { actions.openHealthForm(form.id) }
            )
        case .formAnswer(let answer):
            event(
                date: answer.at, title: answer.formTitle, detail: answerDetail(answer),
                // The shared chip while it waits (P6); a reviewed answer has none, like Documents' "Kept".
                chip: item.isNew ? .toReview : nil,
                identifier: "clientRecord.timeline.answer.\(answer.id.uuidString)",
                onOpen: actions.openAnswer.map { open in { open(answer.id) } }
            )
        case .formLink(let link):
            event(
                date: link.at, title: link.formTitle, detail: linkDetail(link),
                identifier: "clientRecord.timeline.link.\(link.id)",
                onOpen: actions.openLink.map { open in { open(link.id) } }
            )
        case .clientSent(let line):
            event(
                date: line.at, title: words("clientRecord.timeline.clientSent"), detail: sentDetail(line),
                identifier: "clientRecord.timeline.clientSent.\(line.id)", onOpen: nil
            )
        case .consentSigned(let consent):
            event(
                date: consent.effectiveDate, title: consent.displayLabel(kindTitle: words(consent.kind.title)),
                detail: words(consent.source == .inPerson
                    ? "clientRecord.timeline.consentSignedHere" : "clientRecord.timeline.consentSigned"),
                identifier: "clientRecord.timeline.consentSigned.\(consent.id.uuidString)", onOpen: nil
            )
        case .change(let change, let firstName):
            changeRow(change, firstName: firstName)
        }
    }

    // MARK: - Rows

    private func event(
        date: Date?, area: IconTile.Area = .forms, title: String, detail: String?, chip: RecordEventRow.Chip? = nil,
        identifier: String, hint: LocalizedStringKey? = nil, onOpen: (() -> Void)?
    ) -> some View {
        RecordEventRow(
            date: date, area: area, title: title, detail: detail, chip: chip, formatters: formatters, now: now,
            isLast: isLast, identifier: identifier, hint: hint, onOpen: onOpen
        )
    }

    @ViewBuilder
    private var checkinRow: some View {
        switch item.content {
        case .checkin(let checkin):
            event(
                date: checkin.sentAt, area: .messages,
                title: checkinTitle(checkin.feeling), detail: quoted(checkin.note) ?? noComment,
                identifier: "clientRecord.timeline.checkin.\(checkin.id.uuidString)",
                hint: checkin.recordID == nil ? nil : "clientRecord.visit.openHint",
                onOpen: checkin.recordID.map { recordID in { actions.openRecord(recordID) } }
            )
        case .waitingCheckin(let id, let feeling, let note, let sentAt):
            event(
                date: sentAt, area: .messages,
                title: checkinTitle(feeling), detail: quoted(note) ?? noComment, chip: .toSee,
                identifier: "clientRecord.timeline.waitingCheckin.\(id)",
                hint: "clientRecord.timeline.waitingCheckin.hint", onOpen: { actions.openMailboxItem(id) }
            )
        default:
            EmptyView()
        }
    }

    private func incidentRow(_ incident: Incident) -> some View {
        RecordTimelineRow(
            date: incident.occurredAt, dot: .alert, title: words("clientRecord.timeline.kind.reaction"),
            formatters: formatters, now: now, isLast: isLast,
            identifier: "recordHistory.incident.\(incident.id.uuidString)", hint: "incident.row.openHint",
            onOpen: { actions.openIncident(incident) }, details: {
                if let symptoms = incident.symptoms { Text(verbatim: symptoms).foregroundStyle(Palette.ink) }
                let more = [incident.area, incident.actionTaken].compactMap { $0 }
                if !more.isEmpty { Text(spoken: more.joined(separator: " · "), locale: locale) }
            }, badges: {
                IncidentSeverityChip(severity: incident.severity)
                if incident.needsFollowUp {
                    StatusChip(label: "incident.followUp.pending", style: StatusPalette.pending)
                }
            }
        )
    }

    /// The sentence is the row's, not a name (board 7G). Opens what changed: About, or the
    /// later visit.
    private func changeRow(_ change: RecordChange, firstName: String) -> some View {
        RecordTimelineRow(
            date: change.to.date, dot: .quiet,
            title: RecordChangeWording.title(change, firstName: firstName, locale: locale),
            formatters: formatters, now: now, isLast: isLast,
            identifier: "clientRecord.timeline.change.\(change.key)",
            label: Text(verbatim: RecordChangeWording.spoken(
                change, firstName: firstName, formatters: formatters, now: now
            )),
            onOpen: {
                if let visitID = change.visitID { actions.openRecord(visitID) } else { actions.openAbout(change.key) }
            }, details: {
                Text(spoken: RecordChangeWording.detail(change, formatters: formatters, now: now), locale: locale)
            }, badges: {}
        )
    }

    // MARK: - Words

    private func words(_ resource: LocalizedStringResource) -> String {
        resource.resolved(in: locale)
    }

    /// "Check-in: all good".
    private func checkinTitle(_ feeling: CheckinFeeling) -> String {
        let kind = words("clientRecord.timeline.kind.checkin")
        let said = feeling.title.resolved(in: locale)
        return LocalizedStringResource("clientRecord.timeline.checkin.title", defaultValue: "\(kind): \(said)")
            .resolved(in: locale)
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

    /// "3 photos · 1 file".
    private func sentDetail(_ line: ClientSentLine) -> String {
        let photos = LocalizedStringResource(
            "clientRecord.timeline.clientSent.photos", defaultValue: "\(line.photos) photos"
        )
        let files = LocalizedStringResource(
            "clientRecord.timeline.clientSent.files", defaultValue: "\(line.files) files"
        )
        return [line.photos > 0 ? words(photos) : nil, line.files > 0 ? words(files) : nil]
            .compactMap(\.self).joined(separator: " · ")
    }

    private func answerDetail(_ answer: ClientFormAnswerLine) -> String {
        let version = answer.version
        let number = LocalizedStringResource("clientRecord.timeline.version", defaultValue: "Version \(version)")
            .resolved(in: locale)
        // The dot alone would say it is an answer, so the words do too.
        let versionText = "\(words("clientRecord.timeline.kind.answer")) · \(number)"
        guard let result = answer.result else { return versionText }
        return "\(versionText) · \(BidiIsolate.wrap(result))"
    }

    /// The same line as Documents and the link's page (P6, `FormLinkLine`): "Sent yesterday · opened today, 9:12".
    private func linkDetail(_ link: ClientFormLinkStatus) -> String {
        FormLinkLine.line(of: link.link, formatters: formatters, now: now, locale: locale)
            ?? LocalizedStringResource("clientRecord.timeline.link.noAnswer").resolved(in: locale)
    }
}
