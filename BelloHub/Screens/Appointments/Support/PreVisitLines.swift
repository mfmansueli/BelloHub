//
//  PreVisitLines.swift
//  BelloHub
//

import SwiftUI

/// What asks for her attention before a visit: a warning she flagged, the health form, the patch test, each with its
/// step. It informs and never blocks (D16), and it shows no answer of the health form, only whether a warning applies.
/// A missing consent is not a line: the row into the client's Documents says so (D173). A patch-test line that only
/// says the service asks for none is not shown (D127).
struct PreVisitLines {
    let checklist: PreVisitChecklist
    let serviceName: String
    let formatters: Formatters
    let now: Date
    let locale: Locale
    /// It is time to ask for the health form (`HealthFormRequestRule`).
    var canSendHealthForm = false
    /// False while the summary above already offers to send the form (9E): one action, once.
    var showsHealthForm = true

    var all: [PreVisitLine] {
        [contraindicationLine, showsHealthForm ? healthFormLine : nil, patchTestLine].compactMap(\.self)
    }

    private var contraindicationLine: PreVisitLine? {
        let service = serviceName
        switch checklist.contraindications {
        case .noneListed:
            return nil
        case .noHealthForm:
            return PreVisitLine(id: "contraindications", tone: .warning, text: text(
                "preVisit.contra.noForm",
                "No health form on record to compare with what you flagged for \(service)."
            ))
        case .clear:
            // Neutral, not green: a comparison of her notes is never a clearance (the app does not judge health).
            return PreVisitLine(id: "contraindications", tone: .neutral, text: text(
                "preVisit.contra.clear", "Nothing on the health form matches what you flagged for \(service)."
            ))
        case .warnings(let matches, _):
            let list = formatters.list(matches.map(matchText))
            return PreVisitLine(id: "contraindications", tone: .warning, text: text(
                "preVisit.contra.warning",
                "On the health form: \(list). You flagged this for \(service)."
            ))
        }
    }

    /// Only when there is something to do about it: a form signed, or missing with nothing to send yet, is on Health
    /// and consents.
    private var healthFormLine: PreVisitLine? {
        let send: PreVisitLine.Step? = canSendHealthForm ? .sendHealthForm : nil
        guard let signed = checklist.healthFormSignedAt else {
            return send.map {
                PreVisitLine(id: "healthForm", tone: .neutral, text: Text("preVisit.form.none"), step: $0)
            }
        }
        guard checklist.healthFormReviewDue else { return nil }
        let date = formatters.recentDate(signed, now: now)
        return PreVisitLine(id: "healthForm", tone: .warning, text: text(
            "preVisit.form.due", "Health form filled in \(date). It is time to ask for a review."
        ), step: send)
    }

    private var patchTestLine: PreVisitLine? {
        let service = serviceName
        guard AppointmentDetailRules.showsPatchTestLine(checklist.patchTest) else { return nil }
        switch checklist.patchTest {
        case .notRequired:
            return nil
        case .missing:
            return PreVisitLine(id: "patchTest", tone: .warning, text: text(
                "preVisit.patch.missing", "No patch test on record. \(service) asks for one."
            ), step: .record(.patchTest))
        case .stillObserving(let until):
            let when = formatters.dateTime(until)
            return PreVisitLine(id: "patchTest", tone: .warning, text: text(
                "preVisit.patch.observing", "The patch test is still being watched until \(when)."
            ))
        case .clear(let testedAt):
            let date = formatters.recentDate(testedAt, now: now)
            return PreVisitLine(id: "patchTest", tone: .neutral, text: text(
                "preVisit.patch.clear", "Patch test \(date): you noted no reaction."
            ))
        case .resultNotNoted(let checkAt):
            let when = formatters.dateTime(checkAt)
            return PreVisitLine(id: "patchTest", tone: .warning, text: text(
                "preVisit.patch.notNoted", "The patch test was ready to check on \(when). Note what you saw."
            ))
        case .reaction(let testedAt, _):
            let date = formatters.recentDate(testedAt, now: now)
            return PreVisitLine(id: "patchTest", tone: .warning, text: text(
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
