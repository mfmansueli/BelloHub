//
//  ClientModeHealth.swift
//  BelloHub
//

import Foundation

/// The health form in client mode (D252, canvas F15a "Update here"): her current health form asked like one of her
/// forms of questions, one per screen, with the client's last answers already in place, so she changes only what
/// changed. Kept as a new health form in the client's record, on this iPhone only (no server, no link). With no IO.
struct ClientModeHealth: Hashable, Sendable {
    /// One request per question set: the answers in it are not part of what tells two apart.
    func hash(into hasher: inout Hasher) {
        hasher.combine(form.formID)
    }

    /// The health form's version the answers are kept against.
    let version: Int
    /// The questions as client mode asks them (a form of questions with the health form's title).
    let form: CustomForm
    /// Which health question each question is, and which choice each option is.
    let keys: [UUID: String]
    let kinds: [UUID: HealthQuestionKind]
    let optionKeys: [UUID: String]
    /// The answers the client gave last time, in place when client mode opens (and after "Start over").
    let prefill: ClientModeAnswers
    /// What carries over from the last form: the details under a yes still answered yes, and the young person.
    let last: HealthForm?

    /// The questions she asks today (`HealthFormTemplate.allQuestionKeys`, her own included), in the catalog's words.
    /// A key no catalog knows is left out, as the booking page leaves it out. Nil when nothing is left to ask.
    static func make(
        _ snapshot: HealthUpdateSnapshot, title: String, noneLabel: String, now: Date, makeID: () -> UUID = { UUID() }
    ) -> ClientModeHealth? {
        let template = snapshot.template, catalog = snapshot.catalog, last = snapshot.last
        let words = catalog.including(template.ownQuestions)
        var questions: [CustomFormQuestion] = []
        var keys: [UUID: String] = [:]
        var kinds: [UUID: HealthQuestionKind] = [:]
        var optionKeys: [UUID: String] = [:]
        for key in template.allQuestionKeys {
            guard let question = words.question(for: key) else { continue }
            let id = makeID()
            keys[id] = key
            kinds[id] = question.kind
            let required = template.ownQuestions.first { $0.key == key }?.isRequired ?? false
            switch question.kind {
            case .yesNo:
                questions.append(CustomFormQuestion(
                    id: id, text: question.prompt, kind: .yesNo, isRequired: required, options: [.yes, .no]
                ))
            case .text:
                questions.append(CustomFormQuestion(
                    id: id, text: question.prompt, kind: .text, isRequired: required, input: .long
                ))
            case .choices:
                var options = question.options.map { option in
                    let optionID = makeID()
                    optionKeys[optionID] = option.key
                    return FormOption(id: optionID, text: option.name)
                }
                if question.allowsNone {
                    let noneID = makeID()
                    optionKeys[noneID] = HealthOption.noneKey
                    options.append(FormOption(id: noneID, text: noneLabel))
                }
                questions.append(CustomFormQuestion(
                    id: id, text: question.prompt, kind: .multipleChoice, isRequired: required, options: options
                ))
            }
        }
        guard !questions.isEmpty else { return nil }
        let form = CustomForm(
            formID: makeID(), version: 1, title: title, questions: questions, createdAt: now, updatedAt: now
        )
        let health = ClientModeHealth(
            version: template.version, form: form, keys: keys, kinds: kinds, optionKeys: optionKeys,
            prefill: ClientModeAnswers(), last: last
        )
        return health.with(prefill: health.answers(from: last?.answers ?? [:]))
    }

    /// The last answers as client mode holds them: a yes or a no, the words, the choices this version still offers.
    func answers(from health: [String: HealthAnswer]) -> ClientModeAnswers {
        var answers = ClientModeAnswers()
        for (id, key) in keys {
            guard let answer = health[key] else { continue }
            switch (kinds[id], answer) {
            case (.yesNo, .yes): answers.choices[id] = [FormOption.yesID]
            case (.yesNo, .no): answers.choices[id] = [FormOption.noID]
            case (.text, .text(let words)): answers.texts[id] = words
            case (.choices, .choices(let picked)):
                let ids = form.questions.first { $0.id == id }?.options
                    .filter { optionKeys[$0.id].map(picked.contains) ?? false }.map(\.id) ?? []
                if !ids.isEmpty { answers.choices[id] = ids }
            default: continue
            }
        }
        return answers
    }

    /// What the client confirmed or changed, under the health form's keys. A question left empty is not answered.
    func healthAnswers(from answers: ClientModeAnswers) -> [String: HealthAnswer] {
        var health: [String: HealthAnswer] = [:]
        for (id, key) in keys {
            let picked = answers.choices[id] ?? []
            switch kinds[id] {
            case .yesNo:
                if picked.contains(FormOption.yesID) {
                    health[key] = .yes
                } else if picked.contains(FormOption.noID) {
                    health[key] = .no
                }
            case .text:
                let words = (answers.texts[id] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                if !words.isEmpty { health[key] = .text(words) }
            case .choices:
                let chosen = picked.compactMap { optionKeys[$0] }
                if !chosen.isEmpty { health[key] = .choices(chosen) }
            case nil:
                continue
            }
        }
        return health
    }

    /// The new health form, filled by the client here and dated now. Details stay beside a yes still answered yes.
    func filing(_ answers: ClientModeAnswers, clientID: UUID, id: UUID, now: Date) -> HealthForm {
        let health = healthAnswers(from: answers)
        let details = (last?.details ?? [:]).filter { health[$0.key] == .yes }
        return HealthForm(
            id: id, clientID: clientID, formVersion: version, filledBy: .client, isForMinor: last?.isForMinor ?? false,
            signedAt: now, importedFromItemID: nil, answers: health, minorName: last?.minorName,
            details: details.isEmpty ? nil : details
        )
    }

    private func with(prefill: ClientModeAnswers) -> ClientModeHealth {
        ClientModeHealth(
            version: version, form: form, keys: keys, kinds: kinds, optionKeys: optionKeys, prefill: prefill, last: last
        )
    }
}
