//
//  BeforeVisitAboutParts.swift
//  BelloHub
//

import SwiftUI

/// The top of "Before you start" (CV-AN2, CV-NT4): what is important to know, the allergy first in coral, with "See
/// all" into the record's About; the note for this visit, marked when the client wrote it; and the last time, which
/// opens that visit (or Register for it, when nothing was written). Rows of the card's `ListCard`; read only.
struct BeforeVisitAboutParts: View {
    let about: BeforeVisitAbout
    let formatters: Formatters
    let identifierPrefix: String
    @Environment(\.locale) private var locale

    private var summary: BeforeVisitSummary { about.summary }

    var body: some View {
        let shown = summary.shown()
        if !shown.important.isEmpty || !shown.remember.isEmpty { importantPart(shown) }
        if let note = about.visitNote { notePart(note) }
        ForEach(Array(summary.last.enumerated()), id: \.offset) { index, last in
            lastPart(last, isLatest: index == 0)
        }
    }

    // MARK: - Parts

    /// Allergies and sensitivities whole, then the first lines of the rest, the same lines as before (D161).
    private func importantPart(_ shown: BeforeVisitSummary.Shown) -> some View {
        let tone = StatusPalette.attention
        let alerts = summary.startsWithAlert
        return BeforeVisitPart(
            icon: alerts ? .alert : .user, tint: alerts ? tone.foreground : Palette.peachText,
            title: Text("clientProfile.important.title"), identifier: "\(identifierPrefix).beforeVisit.important",
            action: about.onOpenAbout, showsChevron: true
        ) {
            ForEach(shown.important, id: \.self) { part in
                Text(ImportantToKnow.attributed(of: part, in: locale))
                    .foregroundStyle(isAlert(part) ? tone.foreground : Palette.ink)
                    .accessibilityLabel(Text(verbatim: SpokenLabel.join(
                        [ImportantToKnow.text(of: part, in: locale)], locale: locale
                    )))
            }
            ForEach(shown.remember, id: \.self) { Text(verbatim: $0) }
            if about.onOpenAbout != nil {
                Text("home.seeAll")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("\(identifierPrefix).beforeVisit.seeAll")
            }
        }
    }

    private func notePart(_ note: String) -> some View {
        BeforeVisitPart(
            icon: .register, title: Text("newAppointment.note.title"),
            identifier: "\(identifierPrefix).beforeVisit.note"
        ) {
            Text(verbatim: note)
            if about.noteByClient {
                Text("beforeVisit.note.byClient").foregroundStyle(Palette.ink2)
            }
        }
    }

    private func lastPart(_ last: BeforeVisitSummary.LastTime, isLatest: Bool) -> some View {
        let day = formatters.recentDate(last.date, now: about.now)
        let title = isLatest
            ? LocalizedStringResource("beforeVisit.lastTime", defaultValue: "Last time · \(day)")
            : LocalizedStringResource("beforeVisit.lastRecord", defaultValue: "Last record · \(day)")
        return BeforeVisitPart(
            icon: .calendar, title: Text(spoken: title, locale: locale),
            identifier: "\(identifierPrefix).beforeVisit.\(isLatest ? "last" : "lastRecord")",
            action: about.onOpenLast.map { open in { open(last) } }, showsChevron: true
        ) {
            Text(verbatim: last.serviceName)
            ForEach(lines(of: last), id: \.self) { line in
                Text(spoken: line, locale: locale).foregroundStyle(Palette.ink2)
            }
            if !last.isWritten, about.onOpenLast != nil {
                Text("beforeVisit.noteThatDay")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.coralText)
            }
        }
    }

    private func lines(of last: BeforeVisitSummary.LastTime) -> [String] {
        let lines = switch last {
        case .written(let visit): LastVisitDetails.lines(for: visit, locale: locale, list: formatters.list)
        case .unwritten: [String]()
        }
        return lines.isEmpty ? [LocalizedStringResource("beforeVisit.nothingNoted").resolved(in: locale)] : lines
    }

    private func isAlert(_ part: ImportantToKnow.Part) -> Bool {
        switch part {
        case .allergies, .sensitivities: true
        case .field, .note: false
        }
    }
}
