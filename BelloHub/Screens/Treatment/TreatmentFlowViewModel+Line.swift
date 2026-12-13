//
//  TreatmentFlowViewModel+Line.swift
//  BelloHub
//

import Foundation

/// The visit form's line (D163): its dots, what is still needed, what the last visit offers, and what "Repeat" brought.
extension TreatmentFlowViewModel {
    /// Where each field goes on the form.
    var sections: VisitFormSections { VisitFormSections.split(fields, draft: draft) }

    func line(showsMore: Bool) -> VisitLine {
        VisitLine.make(
            sections, draft: draft, missing: marksMissing ? missingKeys : [], showsMore: showsMore,
            saidNoReturn: extras.saidNoReturn,
            asksReturn: profile.template?.asksThing(BuiltInThing.nextSession.rawValue) ?? true
        )
    }

    /// She tried to finalize, and something her template needs is still empty.
    var marksMissing: Bool { showsValidation && !missingKeys.isEmpty && !isFinalized }

    var missingKeys: Set<String> {
        Set(issues.compactMap { issue -> String? in
            if case .missingRequired(let key) = issue { return key }
            return nil
        })
    }

    // MARK: - Last time

    /// What the last visit says for a field still empty (R4). Her words about that day (notes, what to remember, the
    /// reaction, the aftercare) are never offered (`LastVisitPrefill`), and nothing is filled before she says Use.
    func lastTime(_ field: TreatmentFormField) -> String? {
        guard let source = reuseSource else { return nil }
        return LastVisitPrefill.values(from: source, fields: [field], draft: draft)[field.key]
    }

    func useLastTime(_ field: TreatmentFormField) {
        guard let value = lastTime(field) else { return }
        set(value, for: field.key)
    }

    // MARK: - Repeat the last one

    /// How many answers one touch on Repeat would bring: the default parts, only into what is empty.
    var repeatCount: Int {
        guard let source = reuseSource else { return 0 }
        return LastVisitPrefill.values(from: source, fields: fields, draft: draft).count
    }

    /// Copies the default parts in one touch, with Undo in the toast.
    func repeatLast() {
        guard let source = reuseSource else { return }
        repeatParts(VisitReuse.defaultParts(of: source))
        let count = extras.repeated.count
        guard count > 0 else { return }
        toasts.show(TreatmentToast.repeated(count), action: ToastAction(.undo) { [weak self] in
            self?.undoRepeat()
        })
    }

    /// Copies the parts she chose, and remembers what came so its dots say so.
    func repeatParts(_ parts: Set<VisitReuse.Part>) {
        guard let source = reuseSource else { return }
        let before = draft
        extras.carriedBeforeRepeat = carriedFromBase
        applyReuse(parts)
        extras.beforeRepeat = before
        extras.repeatedFrom = source.performedAt ?? source.createdAt
        extras.repeated = draft.values.filter { before.value(for: $0.key) != $0.value }
    }

    /// Takes out only what Repeat brought: what she wrote since stays.
    func undoRepeat() {
        guard let before = extras.beforeRepeat else { return }
        for key in extras.repeated.keys where extras.isRepeated(key, in: draft) {
            draft.set(before.value(for: key), for: key)
        }
        extras.repeated = [:]
        extras.repeatedFrom = nil
        extras.beforeRepeat = nil
        carriedFromBase = extras.carriedBeforeRepeat
        draftChanged()
    }

    // MARK: - Return

    /// "No return visit": chosen, even if it leaves no words in the record.
    func sayNoReturn() {
        extras.saidNoReturn = true
        extras.returnDay = nil
        set("", for: TreatmentFormField.nextSessionKey)
    }

    // MARK: - Reaction

    /// Writes the reaction as the visit's incident (R8). Only after the visit itself is saved, so it never points to a
    /// record that is not there; a failure is a toast and Report a reaction stays on the Saved page.
    func saveReactionIncident() async {
        guard let repository, let record = savedRecord else { return }
        let incident = VisitReactionIncident.make(
            extras: extras, draft: draft, fallback: names.reaction, record: record,
            stamp: VisitReactionIncident.Stamp(id: extras.incidentID ?? makeID(), now: now())
        )
        guard let incident else { return }
        do {
            try await repository.save(incident)
            let isNew = extras.incidentID == nil
            extras.incidentID = incident.id
            if isNew, incident.needsFollowUp { await remind?(clientID, incident.id) }
        } catch {
            toasts.show(TreatmentToast.reactionFailed, kind: .problem)
        }
    }
}
