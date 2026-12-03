//
//  PreVisitChecksCard.swift
//  BelloHub
//

import SwiftUI

/// The checks before a visit as lines with an icon: the service against the health form, the health form, the consent
/// and the patch test. Every line says its meaning in words; the icon and color only repeat it. It informs and never
/// blocks (D16), and it shows no answer of the health form, only whether a warning applies. With `onRecord`, a missing
/// consent or patch test offers the step that records it (WORK-15); with `onSendHealthForm` the health-form line offers
/// to send the form (D62-6, on the line it answers since D127); with `onOpenHealth` the card ends with the way into
/// Health and consents. A patch-test line that only says the service asks for none is not shown (D127).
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
    /// Opens Health and consents; nil ends the card at its last line.
    var onOpenHealth: (() -> Void)?
    @Environment(\.locale) private var locale

    private enum Tone {
        case good
        case warning
        case neutral

        var foreground: Color {
            switch self {
            case .good: Palette.sageText
            case .warning: Palette.amberText
            case .neutral: Palette.ink2
            }
        }

        var icon: Icon {
            switch self {
            case .good: .check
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
            if let onOpenHealth { openHealthLink(onOpenHealth) }
        }
        .padding(.horizontal, Spacing.md)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).strokeBorder(Palette.hairline) }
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
                Button { onRecord(start) } label: {
                    Text(start == .consent ? "health.consent.add" : "health.patch.record")
                }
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

    private func openHealthLink(_ open: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true)
            Button(action: open) { Text("appointment.openHealth") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("appointment.healthLink")
        }
    }

    // MARK: - Lines

    private var lines: [Line] {
        [contraindicationLine, showsHealthForm ? healthFormLine : nil, consentLine, patchTestLine].compactMap { $0 }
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

    private var healthFormLine: Line {
        let send: LineAction? = onSendHealthForm == nil ? nil : .sendHealthForm
        guard let signed = checklist.healthFormSignedAt else {
            return Line(id: "healthForm", tone: .neutral, text: Text("preVisit.form.none"), action: send)
        }
        let date = formatters.recentDate(signed, now: now)
        if checklist.healthFormReviewDue {
            return Line(id: "healthForm", tone: .warning, text: text(
                "preVisit.form.due", "Health form filled in \(date). It is time to ask for a review."
            ), action: send)
        }
        return Line(id: "healthForm", tone: .good, text: text("preVisit.form.signed", "Health form filled in \(date)."))
    }

    private var consentLine: Line {
        guard let signed = checklist.consentSignedAt else {
            return Line(id: "consent", tone: .neutral, text: Text("preVisit.consent.none"), action: .record(.consent))
        }
        let date = formatters.recentDate(signed, now: now)
        return Line(id: "consent", tone: .good, text: text("preVisit.consent.signed", "Consent signed \(date)."))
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
