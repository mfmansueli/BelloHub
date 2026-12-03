//
//  PreVisitChecksCard.swift
//  BelloHub
//

import SwiftUI

/// What is worth knowing before a visit, in one card (9C): the consent already signed as a row that opens Health and
/// consents, and above it a line for each thing that asks for her attention (a warning she flagged, the health form,
/// the patch test) with its step. Every line says its meaning in words; the icon and color only repeat it. It informs
/// and never blocks (D16), and it shows no answer of the health form, only whether a warning applies. A missing
/// consent is not a line: the Health and consents row under it says so. A patch-test line that only says the service
/// asks for none is not shown (D127).
struct PreVisitChecksCard: View {
    let checklist: PreVisitChecklist
    let serviceName: String
    let formatters: Formatters
    let now: Date
    /// Opens Health and consents on the form for what is missing; nil shows the lines only.
    var onRecord: ((ClientHealthStart) -> Void)?
    /// Sends the client her health-form link, when it is time to ask (`HealthFormRequestRule`); nil offers nothing.
    var onSendHealthForm: (() -> Void)?
    /// False while the summary above already offers to send the form (9E): one action, once.
    var showsHealthForm = true
    /// Opens Health and consents, from the signed consent.
    var onOpenHealth: () -> Void = {}
    @Environment(\.locale) private var locale

    /// Nothing to show: the part has no card.
    var isEmpty: Bool { lines.isEmpty && checklist.consentSignedAt == nil }

    private enum Tone {
        case warning
        case neutral

        var foreground: Color {
            switch self {
            case .warning: Palette.amberText
            case .neutral: Palette.ink2
            }
        }

        var icon: Icon {
            switch self {
            case .warning: .alert
            case .neutral: .info
            }
        }
    }

    /// The step a line offers for what it misses.
    private enum LineAction {
        case record(ClientHealthStart)
        case sendHealthForm
    }

    private struct Line: Identifiable {
        let id: String
        let tone: Tone
        let text: Text
        var action: LineAction?
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                if index > 0 {
                    Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true)
                }
                HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
                    Image(icon: line.tone.icon)
                        .iconFont(14, weight: .semibold)
                        .foregroundStyle(line.tone.foreground)
                        .iconFrame(width: 20)
                        .accessibilityHidden(true)
                    line.text
                        .font(Typography.meta)
                        .foregroundStyle(line.tone.foreground)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, Spacing.row)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("preVisit.line.\(line.id)")
                if let action = line.action { actionButton(action) }
            }
            if let signed = checklist.consentSignedAt { consentRow(signed) }
        }
        .padding(.horizontal, Spacing.md)
        .belloCard()
        // A container: without it the card's identifier replaces each line's and each button's own (WORK-15's
        // "Add consent" answered as preVisit.checks).
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("preVisit.checks")
    }

    @ViewBuilder
    private func actionButton(_ action: LineAction) -> some View {
        switch action {
        case .record(let start):
            if let onRecord {
                Button { onRecord(start) } label: { Text("health.patch.record") }
                .buttonStyle(.belloLink)
                .padding(.leading, 20 + Spacing.row)
                .accessibilityIdentifier("preVisit.action.\(start.rawValue)")
            }
        case .sendHealthForm:
            if let onSendHealthForm {
                Button(action: onSendHealthForm) { Text("appointment.sendHealthForm") }
                    .buttonStyle(.belloLink)
                    .padding(.leading, 20 + Spacing.row)
                    .accessibilityIdentifier("appointment.sendHealthFormButton")
            }
        }
    }

    @ViewBuilder
    private func consentRow(_ signed: Date) -> some View {
        if !lines.isEmpty { Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true) }
        Button(action: onOpenHealth) {
            ListRowContent(title: Text("consent.title.edit"), accessories: [.chevron]) {
                IconTile(icon: .shield, area: .clients)
            } details: {
                Text(spoken: LocalizedStringResource(
                    "health.consent.signedOn", defaultValue: "Signed · \(formatters.recentDate(signed, now: now))"
                ), locale: locale)
            }
            .padding(.vertical, Spacing.row)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("preVisit.line.consent")
    }

    // MARK: - Lines

    private var lines: [Line] {
        [contraindicationLine, showsHealthForm ? healthFormLine : nil, patchTestLine].compactMap(\.self)
    }

    private var contraindicationLine: Line? {
        let service = serviceName
        switch checklist.contraindications {
        case .noneListed:
            return nil
        case .noHealthForm:
            return Line(id: "contraindications", tone: .warning, text: text(
                "preVisit.contra.noForm",
                "No health form on record to compare with what you flagged for \(service)."
            ))
        case .clear:
            // Neutral, not green: a comparison of her notes is never a clearance (the app does not judge health).
            return Line(id: "contraindications", tone: .neutral, text: text(
                "preVisit.contra.clear", "Nothing on the health form matches what you flagged for \(service)."
            ))
        case .warnings(let matches, _):
            let list = formatters.list(matches.map(matchText))
            return Line(id: "contraindications", tone: .warning, text: text(
                "preVisit.contra.warning",
                "On the health form: \(list). You flagged this for \(service)."
            ))
        }
    }

    /// Only when there is something to do about it: a form signed, or missing with nothing to send yet, is on Health
    /// and consents.
    private var healthFormLine: Line? {
        let send: LineAction? = onSendHealthForm == nil ? nil : .sendHealthForm
        guard let signed = checklist.healthFormSignedAt else {
            return send.map { Line(id: "healthForm", tone: .neutral, text: Text("preVisit.form.none"), action: $0) }
        }
        guard checklist.healthFormReviewDue else { return nil }
        let date = formatters.recentDate(signed, now: now)
        return Line(id: "healthForm", tone: .warning, text: text(
            "preVisit.form.due", "Health form filled in \(date). It is time to ask for a review."
        ), action: send)
    }

    private var patchTestLine: Line? {
        let service = serviceName
        guard AppointmentDetailRules.showsPatchTestLine(checklist.patchTest) else { return nil }
        switch checklist.patchTest {
        case .notRequired:
            return nil
        case .missing:
            return Line(id: "patchTest", tone: .warning, text: text(
                "preVisit.patch.missing", "No patch test on record. \(service) asks for one."
            ), action: .record(.patchTest))
        case .stillObserving(let until):
            let when = formatters.dateTime(until)
            return Line(id: "patchTest", tone: .warning, text: text(
                "preVisit.patch.observing", "The patch test is still being watched until \(when)."
            ))
        case .clear(let testedAt):
            let date = formatters.recentDate(testedAt, now: now)
            return Line(id: "patchTest", tone: .neutral, text: text(
                "preVisit.patch.clear", "Patch test \(date): you noted no reaction."
            ))
        case .reaction(let testedAt, _):
            let date = formatters.recentDate(testedAt, now: now)
            return Line(id: "patchTest", tone: .warning, text: text(
                "preVisit.patch.reaction", "Patch test \(date): you noted a reaction."
            ))
        }
    }

    private func matchText(_ line: ContraindicationLine) -> String {
        switch line {
        case .answer(let question, let option):
            option.map { "\(question): \($0)" } ?? question
        case .minor:
            LocalizedStringResource("preVisit.contra.minor").resolved(in: locale)
        }
    }

    private func text(_ key: StaticString, _ defaultValue: String.LocalizationValue) -> Text {
        Text(spoken: LocalizedStringResource(key, defaultValue: defaultValue), locale: locale)
    }
}
