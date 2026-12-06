//
//  ExportBundleBuilder+Account.swift
//  BelloHub
//

import Foundation

/// PRIV-04: the rest of her account in Export all, beside clients, visits and records: health forms (one row per
/// answer), consents (kind and date; signatures stay in the vault), patch tests, reactions, treatment plans (+Plans),
/// services, products,
/// credentials and the log of chats she opened (kind and date, never the text). Pure, like the builder.
extension ExportBundleBuilder {
    func healthFormsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let forms = snapshot.healthForms.sorted { ($0.signedAt ?? .distantPast) < ($1.signedAt ?? .distantPast) }
        let rows = forms.flatMap { form -> [[String]] in
            let head = [
                names[form.clientID] ?? "",
                form.signedAt.map(formatters.shortDate) ?? "",
                localized(form.filledBy == .client
                    ? "exportRecord.doc.form.byClient" : "exportRecord.doc.form.atVisit"),
                form.isForMinor ? (form.minorName ?? localized("export.csv.yes")) : ""
            ]
            let lines = snapshot.formLines[form.id] ?? []
            return lines.isEmpty ? [head + ["", ""]] : lines.map { head + [$0.question, $0.answer] }
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.date", "export.csv.filledBy", "export.csv.minor", "export.csv.question",
            "export.csv.answer"
        ].map(localized), rows: rows)
    }

    func consentsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let rows = snapshot.consents.sorted { $0.effectiveDate < $1.effectiveDate }.map { consent -> [String] in
            [
                names[consent.clientID] ?? "",
                consent.displayLabel(kindTitle: String(localized: consent.kind.title.localized(in: locale))),
                localized(consent.isSigned ? "export.csv.yes" : "export.csv.no"),
                formatters.shortDate(consent.effectiveDate),
                consent.note ?? ""
            ]
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.consent", "export.csv.signed", "export.csv.date", "export.csv.note"
        ].map(localized), rows: rows)
    }

    func patchTestsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let rows = snapshot.patchTests.sorted { $0.testedAt < $1.testedAt }.map { test -> [String] in
            let result: String.LocalizationValue = switch test.result {
            case .noReaction: "health.patch.result.none"
            case .mildReaction: "health.patch.result.mild"
            case .reaction: "health.patch.result.reaction"
            // A document says what is there: no result yet (the app's "Check later" is a reminder, not a result).
            case nil: "health.patch.result.notNoted"
            }
            return [
                names[test.clientID] ?? "", formatters.shortDate(test.testedAt), test.product, test.area ?? "",
                localized(result), formatters.duration(minutes: test.observedHours * 60), test.notes ?? ""
            ]
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.date", "export.csv.product", "export.csv.area", "export.csv.result",
            "export.csv.observed", "export.csv.notes"
        ].map(localized), rows: rows)
    }

    func incidentsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let rows = snapshot.incidents.sorted { $0.occurredAt < $1.occurredAt }.map { incident -> [String] in
            [
                names[incident.clientID] ?? "", formatters.shortDate(incident.occurredAt),
                String(localized: incident.severity.title.localized(in: locale)), incident.area ?? "",
                incident.symptoms ?? "", incident.actionTaken ?? "", incident.followUp ?? ""
            ]
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.date", "export.csv.severity", "export.csv.area", "export.csv.symptoms",
            "export.csv.actionTaken", "export.csv.followUp"
        ].map(localized), rows: rows)
    }

    func servicesTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let rows = snapshot.services.sorted { $0.position < $1.position }.map { service -> [String] in
            [
                service.name, service.category, formatters.minutes(service.durationMinutes),
                service.priceAmount.map(formatters.money) ?? "", service.aftercareTemplate ?? "",
                service.contraindications.joined(separator: "; "),
                localized(service.isActive ? "export.csv.yes" : "export.csv.no")
            ]
        }
        return CSVTable(header: [
            "export.csv.service", "export.csv.category", "export.csv.duration", "export.csv.price",
            "export.csv.aftercare", "export.csv.contraindications", "export.csv.active"
        ].map(localized), rows: rows)
    }

    func productsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let rows = snapshot.products.sorted { $0.position < $1.position }.map { product -> [String] in
            [product.name, product.brand, String(localized: product.category.label.localized(in: locale)), product.note]
        }
        return CSVTable(header: [
            "export.csv.product", "export.csv.brand", "export.csv.category", "export.csv.note"
        ].map(localized), rows: rows)
    }

    func credentialsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let rows = snapshot.credentials.sorted { $0.position < $1.position }.map { credential -> [String] in
            [
                credential.title, credential.institution, credential.year.map(String.init) ?? "",
                credential.registrationNumber ?? ""
            ]
        }
        return CSVTable(header: [
            "export.csv.credential", "export.csv.institution", "export.csv.year", "export.csv.registration"
        ].map(localized), rows: rows)
    }

    func messagesTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let rows = snapshot.messageLogs.sorted { $0.openedAt < $1.openedAt }.map { log -> [String] in
            [
                names[log.clientID] ?? "", formatters.shortDate(log.openedAt),
                formatters.time(log.openedAt, use24Hour: snapshot.profile?.use24Hour), log.channel.rawValue,
                log.template
            ]
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.date", "export.csv.time", "export.csv.channel", "export.csv.messageKind"
        ].map(localized), rows: rows)
    }

    /// The files of the account part, in the order they are listed in the archive.
    func accountEntries(_ snapshot: ExportSnapshot) -> [ExportEntry] {
        [
            ExportEntry(name: "health_forms.csv", data: healthFormsTable(snapshot).data),
            ExportEntry(name: "consents.csv", data: consentsTable(snapshot).data),
            ExportEntry(name: "patch_tests.csv", data: patchTestsTable(snapshot).data),
            ExportEntry(name: "reactions.csv", data: incidentsTable(snapshot).data),
            ExportEntry(name: "treatment_plans.csv", data: plansTable(snapshot).data),
            ExportEntry(name: "services.csv", data: servicesTable(snapshot).data),
            ExportEntry(name: "products.csv", data: productsTable(snapshot).data),
            ExportEntry(name: "credentials.csv", data: credentialsTable(snapshot).data),
            ExportEntry(name: "messages.csv", data: messagesTable(snapshot).data)
        ]
    }

    func clientNameIndex(_ snapshot: ExportSnapshot) -> [UUID: String] {
        Dictionary(snapshot.clients.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first })
    }

    func localized(_ key: String.LocalizationValue) -> String {
        String(localized: LocalizedStringResource(key, locale: locale))
    }
}
