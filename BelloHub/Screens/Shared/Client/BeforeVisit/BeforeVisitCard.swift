//
//  BeforeVisitCard.swift
//  BelloHub
//

import SwiftUI

/// The summary read before a visit (`BeforeVisitSummary`): important, remember, last time, in that order. The same
/// card in the appointment, in the client's record and in About over the visit form. Read only.
struct BeforeVisitCard: View {
    let summary: BeforeVisitSummary
    let firstName: String
    let formatters: Formatters
    let now: Date
    /// Off in the client's record, where About has it.
    var showsRemember = true
    /// Off in the client's record, where a new client already says so in History.
    var showsFirstTime = true
    /// Every line, where there is nothing else to open (About over the visit form).
    var showsAll = false
    var identifier = "beforeVisit"
    /// Opens what is always true about the client; nil where it is already open.
    var onOpenAbout: (() -> Void)?
    var onOpenLast: ((BeforeVisitSummary.LastTime) -> Void)?
    @Environment(\.locale) private var locale

    private var shown: BeforeVisitSummary.Shown {
        summary.shown(includesRemember: showsRemember, limit: showsAll ? .max : BeforeVisitSummary.restShown)
    }

    var body: some View {
        let shown = shown
        VStack(alignment: .leading, spacing: 0) {
            if !shown.important.isEmpty { importantPart(shown) }
            if !shown.remember.isEmpty { rememberPart(shown) }
            if summary.isFirstTime, showsFirstTime { firstTimePart }
            ForEach(Array(summary.last.enumerated()), id: \.offset) { index, last in
                if index > 0 || !shown.remember.isEmpty { divider }
                lastPart(last, isLatest: index == 0)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }

    // MARK: - Parts

    private func importantPart(_ shown: BeforeVisitSummary.Shown) -> some View {
        let tone = StatusPalette.attention
        return BeforeVisitPart(
            icon: .alert, tint: tone.foreground, ink: tone.foreground, title: Text("clientProfile.important.title"),
            identifier: "\(identifier).important", action: onOpenAbout
        ) {
            ForEach(shown.important, id: \.self) { part in
                Text(ImportantToKnow.attributed(of: part, in: locale))
                    .accessibilityLabel(Text(verbatim: SpokenLabel.join(
                        [ImportantToKnow.text(of: part, in: locale)], locale: locale
                    )))
            }
            if shown.remember.isEmpty { more(shown.hidden) }
        }
        // A rectangle: a plain color background takes the card's rounded shape, and the part is not the whole card.
        .background { Rectangle().fill(tone.background) }
    }

    private func rememberPart(_ shown: BeforeVisitSummary.Shown) -> some View {
        BeforeVisitPart(
            icon: .user, title: Text("beforeVisit.remember"), identifier: "\(identifier).remember", action: onOpenAbout
        ) {
            ForEach(shown.remember, id: \.self) { Text(verbatim: $0) }
            more(shown.hidden)
        }
    }

    private var firstTimePart: some View {
        BeforeVisitPart(
            icon: .user, title: Text("beforeVisit.firstTime"), identifier: "\(identifier).firstTime",
            action: onOpenAbout
        ) {
            if summary.hasNothingNoted {
                Text(spoken: LocalizedStringResource(
                    "beforeVisit.nothingAbout", defaultValue: "Nothing noted about \(firstName) yet."
                ), locale: locale)
                .foregroundStyle(Palette.ink2)
            }
        }
    }

    private func lastPart(_ last: BeforeVisitSummary.LastTime, isLatest: Bool) -> some View {
        let day = formatters.recentDate(last.date, now: now)
        let title = isLatest
            ? LocalizedStringResource("beforeVisit.lastTime", defaultValue: "Last time · \(day)")
            : LocalizedStringResource("beforeVisit.lastRecord", defaultValue: "Last record · \(day)")
        return BeforeVisitPart(
            icon: .calendar, title: Text(spoken: title, locale: locale),
            identifier: isLatest ? "\(identifier).last" : "\(identifier).lastRecord",
            action: onOpenLast.map { open in { open(last) } }, showsChevron: last.isWritten
        ) {
            Text(verbatim: last.serviceName)
            ForEach(lines(of: last), id: \.self) { line in
                Text(spoken: line, locale: locale).foregroundStyle(Palette.ink2)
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

    @ViewBuilder
    private func more(_ hidden: Int) -> some View {
        if hidden > 0 {
            Text(spoken: LocalizedStringResource(
                "beforeVisit.more", defaultValue: "See \(hidden) more in About \(firstName)"
            ), locale: locale)
            .font(Typography.metaStrong)
            .foregroundStyle(summary.remember.isEmpty || !showsRemember ? Palette.coralText : Palette.roseText)
            .accessibilityIdentifier("\(identifier).more")
        }
    }

    private var divider: some View {
        Rectangle().fill(Palette.hairline).frame(height: 1).padding(.leading, BeforeVisitPart<Text>.textInset)
            .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview {
    BeforeVisitCard(
        summary: BeforeVisitSummary(
            important: ImportantToKnow(allergies: ["Fragrance"], sensitivities: ["Acids over 20%"], note: "Warm water"),
            remember: ["Extraction on the T zone only", "Prefers late afternoon", "Quiet room"]
        ),
        firstName: "Marina", formatters: Formatters(locale: .current, timeZone: .current, currencyCode: "USD"),
        now: Date()
    )
    .padding()
}
#endif
