//
//  RecordExportDocumentBuilder.swift
//  BelloHub
//

import Foundation

/// Lays `RecordExportContent` out as a `RecordExportDocument`: which words and in which order. It adds nothing the
/// selector left out. Words come from `resolve` (her language), dates from `formatters`.
struct RecordExportDocumentBuilder {
    let resolve: (LocalizedStringResource) -> String
    let formatters: Formatters
    let professionalName: String
    let now: Date
    /// The answers of a health form as rows (`HealthAnswerSummary`, read against the questions of its version).
    var formRows: (HealthForm) -> [HealthAnswerSummary.Row] = { _ in [] }

    typealias Section = RecordExportDocument.Section

    /// `photoData` holds the processed image of each included photo; a photo with no data is left out of the PDF.
    func document(for content: RecordExportContent, photoData: [UUID: Data]) -> RecordExportDocument {
        let name = content.clientName
        let date = formatters.shortDate(now)
        var sections: [Section] = []
        if let health = content.health { sections.append(healthSection(health)) }
        sections += content.healthForms.map(formSection)
        if !content.patchTests.isEmpty { sections.append(patchTestSection(content.patchTests)) }
        if let knowledge = content.knowledge { sections.append(knowledgeSection(knowledge)) }
        if !content.consents.isEmpty { sections.append(consentSection(content.consents)) }
        if !content.files.isEmpty { sections.append(fileSection(content.files)) }
        if !content.plans.isEmpty { sections.append(planSection(content.plans)) }
        sections += content.treatments.map(treatmentSection)
        if !content.incidents.isEmpty { sections.append(incidentSection(content.incidents)) }
        let pictures = content.photos.compactMap { photo in photoData[photo.id].map { (photo, $0) } }
        if !pictures.isEmpty { sections.append(photoSection(pictures)) }
        return RecordExportDocument(
            title: resolve(LocalizedStringResource("exportRecord.doc.title", defaultValue: "\(name) · Client record")),
            subtitle: resolve(LocalizedStringResource(
                "exportRecord.doc.subtitle", defaultValue: "\(professionalName) · exported \(date)"
            )),
            fileName: ExportFileName.make(clientName: name, suffix: resolve("exportRecord.doc.fileSuffix")),
            sections: sections,
            footer: resolve("exportRecord.footer")
        )
    }

    // MARK: - Sections

    private func healthSection(_ health: RecordExportContent.Health) -> Section {
        var items: [RecordExportDocument.Item] = []
        if !health.allergies.isEmpty {
            items.append(.line(label: resolve("exportRecord.doc.allergies"), value: formatters.list(health.allergies)))
        }
        if !health.sensitivities.isEmpty {
            items.append(.line(
                label: resolve("exportRecord.doc.sensitivities"), value: formatters.list(health.sensitivities)
            ))
        }
        if let note = health.importantNote {
            items.append(.line(label: resolve("exportRecord.doc.importantNote"), value: note))
        }
        for line in health.rememberedLines {
            items.append(.line(label: resolve(line.since(formatters: formatters)), value: line.text))
        }
        items += health.fields.map(entryItem)
        return Section(heading: resolve("exportRecord.doc.health"), items: items)
    }

    /// One health form: who filled it in, for whom, and every answer, as the client gave them.
    private func formSection(_ form: HealthForm) -> Section {
        let heading: String
        if let signed = form.signedAt {
            let date = formatters.shortDate(signed)
            heading = resolve(LocalizedStringResource("exportRecord.doc.form", defaultValue: "Health form · \(date)"))
        } else {
            heading = resolve("health.section.forms")
        }
        let filler: LocalizedStringResource = form.filledBy == .client
            ? "exportRecord.doc.form.byClient" : "exportRecord.doc.form.atVisit"
        var items: [RecordExportDocument.Item] = [.text(resolve(filler))]
        if form.isForMinor {
            items.append(.line(label: resolve("exportRecord.doc.form.minor"), value: form.minorName ?? ""))
        }
        items += formRows(form).map { .line(label: $0.name, value: $0.value) }
        return Section(heading: heading, items: items)
    }

    /// Each patch test as "date · product" and what the skin did, with the area and how long it was watched.
    private func patchTestSection(_ tests: [PatchTest]) -> Section {
        let items = tests.map { test -> RecordExportDocument.Item in
            let date = formatters.shortDate(test.testedAt)
            let result: LocalizedStringResource = switch test.result {
            case .noReaction: "health.patch.result.none"
            case .mildReaction: "health.patch.result.mild"
            case .reaction: "health.patch.result.reaction"
            // A printed copy says what is there: no result yet ("Check later" is the app's reminder).
            case nil: "health.patch.result.notNoted"
            }
            let parts = [resolve(result), test.area, formatters.duration(minutes: test.observedHours * 60), test.notes]
                .compactMap { $0 }.filter { !$0.isEmpty }
            return .line(label: "\(date) · \(test.product)", value: parts.joined(separator: " · "))
        }
        return Section(heading: resolve("health.section.patchTests"), items: items)
    }

    private func knowledgeSection(_ knowledge: RecordExportContent.Knowledge) -> Section {
        var items: [RecordExportDocument.Item] = []
        if !knowledge.preferences.isEmpty {
            items.append(.line(
                label: resolve("clientKnowledge.section.preferences"), value: formatters.list(knowledge.preferences)
            ))
        }
        if !knowledge.recurringRequests.isEmpty {
            items.append(.line(
                label: resolve("clientKnowledge.section.recurringRequests"),
                value: formatters.list(knowledge.recurringRequests)
            ))
        }
        return Section(heading: resolve("exportRecord.doc.knowledge"), items: items)
    }

    /// Each consent record as her label (or the kind's title) with "Signed <date>" or "Not signed" (D55). One signed by
    /// link adds who signed, the drawn signature and the selfie (D188, D191).
    private func consentSection(_ consents: [ConsentRecord]) -> Section {
        let items = consents.flatMap { consent -> [RecordExportDocument.Item] in
            [consentLine(consent)] + linkProof(consent)
        }
        return Section(heading: resolve("exportRecord.doc.consent"), items: items)
    }

    private func linkProof(_ consent: ConsentRecord) -> [RecordExportDocument.Item] {
        guard consent.source.isSignedByClient else { return [] }
        var items: [RecordExportDocument.Item] = []
        if let name = consent.signedName {
            items.append(.line(label: resolve("exportRecord.doc.signedBy"), value: name))
        }
        if let signature = consent.signature {
            items.append(.photo(image: signature.drawing, caption: resolve("exportRecord.doc.signature")))
            if let selfie = signature.selfie {
                items.append(.photo(image: selfie, caption: resolve("exportRecord.doc.selfie")))
            }
        }
        return items
    }

    /// Each file as its name and "date · From the client"; a picture is drawn too.
    private func fileSection(_ files: [ClientFile]) -> Section {
        let items = files.flatMap { file -> [RecordExportDocument.Item] in
            let name = ClientFileRules.displayName(file) ?? resolve("clientRecord.documents.file")
            let parts = [formatters.shortDate(file.createdAt)]
                + (file.fromClient ? [resolve("clientRecord.documents.fromClient")] : [])
            var items: [RecordExportDocument.Item] = [.line(label: name, value: parts.joined(separator: " · "))]
            if file.document.kind == .photo { items.append(.photo(image: file.document.data, caption: name)) }
            return items
        }
        return Section(heading: resolve("exportRecord.doc.files"), items: items)
    }

    private func consentLine(_ consent: ConsentRecord) -> RecordExportDocument.Item {
        let value: String
        if consent.isSigned {
            let signed = formatters.shortDate(consent.effectiveDate)
            value = resolve(LocalizedStringResource("exportRecord.doc.signed", defaultValue: "Signed \(signed)"))
        } else {
            value = resolve("exportRecord.doc.notSigned")
        }
        return .line(label: consent.displayLabel(kindTitle: resolve(consent.kind.title)), value: value)
    }

    /// Each plan as its name and service, then "4 of 6 sessions done · every 4 weeks", when it started, how it ended
    /// and her notes when the copy carries them.
    private func planSection(_ plans: [RecordExportContent.Plan]) -> Section {
        let items = plans.map { entry -> RecordExportDocument.Item in
            let plan = entry.plan
            let done = entry.progress.completedSessions
            let total = entry.progress.totalSessions
            let every = formatters.weeks(plan.intervalWeeks)
            let started = formatters.shortDate(plan.startDate)
            var parts = [
                resolve(LocalizedStringResource(
                    "exportRecord.doc.plan.progress", defaultValue: "\(done) of \(total) sessions done · every \(every)"
                )),
                resolve(LocalizedStringResource("exportRecord.doc.plan.started", defaultValue: "Started \(started)"))
            ]
            if let ending = plan.ending {
                let day = plan.endedAt.map(formatters.shortDate) ?? ""
                parts.append("\(resolve(ending.title)) \(day)".trimmingCharacters(in: .whitespaces))
            }
            if let notes = plan.notes, !notes.isEmpty { parts.append(notes) }
            let service = plan.serviceName.flatMap { $0 == plan.title ? nil : $0 }
            let label = [plan.title, service].compactMap { $0 }.joined(separator: " · ")
            return .line(label: label, value: parts.joined(separator: " · "))
        }
        return Section(heading: resolve("exportRecord.doc.plans"), items: items)
    }

    private func treatmentSection(_ treatment: RecordExportContent.Treatment) -> Section {
        let record = treatment.record
        // What the record says now, so a corrected value shows as corrected and the log below says why.
        let current = RecordCurrentValues(record: record, corrections: treatment.corrections)
        let service = record.serviceName
        // The visit day when she noted one; records from before it existed show the day they were written.
        let date = formatters.shortDate(current.performedAt ?? record.createdAt)
        var items: [RecordExportDocument.Item] = [
            .line(label: resolve("exportRecord.doc.result"), value: resolve(record.result.title))
        ]
        if let addOns = record.addOns, !addOns.isEmpty {
            items.insert(.line(label: resolve("appointment.addOns"), value: formatters.list(addOns)), at: 0)
        }
        let products = current.products
        if !products.isEmpty {
            items.append(.line(label: resolve("exportRecord.doc.products"), value: formatters.list(products)))
        }
        for field in RecordCorrectableField.allCases where field != .productsUsed {
            if let value = current.value(field), !value.isEmpty {
                items.append(.line(label: resolve(field.title), value: value))
            }
        }
        items += current.entries().map(entryItem)
        items += treatment.corrections.map { correctionItem($0, record: record) }
        return Section(
            heading: resolve(LocalizedStringResource("exportRecord.doc.visit", defaultValue: "\(service) · \(date)")),
            items: items
        )
    }

    /// One of her own fields, as the app reads it: yes and no in words, a number with its unit.
    private func entryItem(_ entry: RecordFieldEntry) -> RecordExportDocument.Item {
        .line(label: entry.name, value: RecordEntryText.text(entry, formatters: formatters, locale: formatters.locale))
    }

    /// The name of the field a correction changed: a field of its own, one of her template's (by its name on the
    /// record), the visit day, or the stored key when this version does not know it.
    private func fieldName(_ key: String, record: TreatmentRecord) -> String {
        if key == RecordCurrentValues.performedAtKey { return resolve("record.field.visitDate") }
        switch RecordEditableField.field(forKey: key, in: record) {
        case .standard(let field): return resolve(field.title)
        case .entry(_, let name, _, _): return name
        case nil: return key
        }
    }

    private func correctionItem(_ correction: RecordCorrection, record: TreatmentRecord) -> RecordExportDocument.Item {
        let date = formatters.dateTime(correction.createdAt)
        let field = fieldName(correction.fieldKey, record: record)
        let reason = correction.reason ?? ""
        let text = resolve(LocalizedStringResource(
            "exportRecord.doc.correction", defaultValue: "Correction, \(date), \(field): \(reason)"
        ))
        return .text(text)
    }

    private func incidentSection(_ incidents: [Incident]) -> Section {
        let items = incidents.map { incident -> RecordExportDocument.Item in
            let date = formatters.shortDate(incident.occurredAt)
            let severity = resolve(incident.severity.title)
            let parts = [incident.symptoms, incident.area, incident.actionTaken].compactMap { $0 }
            return .line(
                label: resolve(LocalizedStringResource(
                    "exportRecord.doc.incident", defaultValue: "\(date) · \(severity)"
                )),
                value: parts.joined(separator: " · ")
            )
        }
        return Section(heading: resolve("exportRecord.doc.incidents"), items: items)
    }

    private func photoSection(_ pictures: [(Photo, Data)]) -> Section {
        let items = pictures.map { photo, data -> RecordExportDocument.Item in
            let kind = resolve(photo.kind.title)
            let date = formatters.shortDate(photo.takenAt)
            return .photo(image: data, caption: "\(kind) · \(date)")
        }
        return Section(heading: resolve("exportRecord.doc.photos"), items: items)
    }
}
