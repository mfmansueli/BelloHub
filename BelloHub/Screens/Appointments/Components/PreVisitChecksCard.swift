//
//  PreVisitChecksCard.swift
//  BelloHub
//

import SwiftUI

/// The checks before a visit as lines with an icon: the service against the health form, the health form, the consent
/// and the patch test. Every line says its meaning in words; the icon and color only repeat it. It informs and never
/// blocks (D16), and it shows no answer of the health form, only whether a warning applies. With `onRecord`, a missing
/// consent or patch test offers the step that records it (WORK-15).
struct PreVisitChecksCard: View {
    let checklist: PreVisitChecklist
    let serviceName: String
    let formatters: Formatters
    let now: Date
    /// Opens Health and consents on the form for what is missing; nil shows the lines only.
    var onRecord: ((ClientHealthStart) -> Void)?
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

    private struct Line: Identifiable {
        let id: String
        let tone: Tone
        let text: Text
        /// The step that records what this line misses.
        var action: ClientHealthStart?
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                if index > 0 {
                    Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true)
                }
                HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
                    Image(icon: line.tone.icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(line.tone.foreground)
                        .frame(width: 20)
                        .accessibilityHidden(true)
                    line.text
                        .font(Typography.meta)
                        .foregroundStyle(line.tone.foreground)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, Spacing.row)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("preVisit.line.\(line.id)")
                if let action = line.action, let onRecord { actionButton(action, onRecord: onRecord) }
            }
        }
        .padding(.horizontal, Spacing.md)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: Radius.tile, style: .continuous).strokeBorder(Palette.hairline) }
        // A container: without it the card's identifier replaces each line's and each button's own (WORK-15's
        // "Add consent" answered as preVisit.checks).
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("preVisit.checks")
    }

    private func actionButton(
        _ action: ClientHealthStart, onRecord: @escaping (ClientHealthStart) -> Void
    ) -> some View {
        Button { onRecord(action) } label: {
            Text(action == .consent ? "health.consent.add" : "health.patch.record")
                .font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                .frame(minHeight: Spacing.touchTarget, alignment: .leading)
        }
        .padding(.leading, 20 + Spacing.row)
        .accessibilityIdentifier("preVisit.action.\(action.rawValue)")
    }

    // MARK: - Lines

    private var lines: [Line] {
        [contraindicationLine, healthFormLine, consentLine, patchTestLine].compactMap { $0 }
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
        guard let signed = checklist.healthFormSignedAt else {
            return Line(id: "healthForm", tone: .neutral, text: Text("preVisit.form.none"))
        }
        let date = formatters.recentDate(signed, now: now)
        if checklist.healthFormReviewDue {
            return Line(id: "healthForm", tone: .warning, text: text(
                "preVisit.form.due", "Health form filled in \(date). It is time to ask for a review."
            ))
        }
        return Line(id: "healthForm", tone: .good, text: text("preVisit.form.signed", "Health form filled in \(date)."))
    }

    private var consentLine: Line {
        guard let signed = checklist.consentSignedAt else {
            return Line(id: "consent", tone: .neutral, text: Text("preVisit.consent.none"), action: .consent)
        }
        let date = formatters.recentDate(signed, now: now)
        return Line(id: "consent", tone: .good, text: text("preVisit.consent.signed", "Consent signed \(date)."))
    }

    private var patchTestLine: Line {
        let service = serviceName
        switch checklist.patchTest {
        case .notRequired:
            // Neutral, not green: "the service does not ask for one" is a fact of her catalog, never a clearance.
            return Line(id: "patchTest", tone: .neutral, text: text(
                "preVisit.patch.notRequired", "\(service) does not ask for a patch test."
            ))
        case .missing:
            return Line(id: "patchTest", tone: .warning, text: text(
                "preVisit.patch.missing", "No patch test on record. \(service) asks for one."
            ), action: .patchTest)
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
        Text(LocalizedStringResource(key, defaultValue: defaultValue).localized(in: locale))
    }
}
