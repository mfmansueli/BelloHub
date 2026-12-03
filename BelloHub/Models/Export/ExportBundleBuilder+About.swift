//
//  ExportBundleBuilder+About.swift
//  BelloHub
//

import Foundation

/// What she keeps about each client (M2): the lines she remembers always, the fields about the client with what they
/// said before, and her own fields of each visit. One row per line, field or change, with the words the app uses.
extension ExportBundleBuilder {
    /// The undated note first, then each dated line, oldest first, with the visit or the form it came from.
    func rememberedTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let services = Dictionary(snapshot.records.map { ($0.id, $0.serviceName) }) { first, _ in first }
        let responses = Dictionary(snapshot.formResponses.map { ($0.id, $0) }) { first, _ in first }
        let rows = snapshot.clients.sorted(by: Self.byName).flatMap { client in
            RememberedLines.items(of: client).map { item -> [String] in
                guard case .line(let line) = item else { return [client.name, "", item.text, ""] }
                let origin = line.recordID.flatMap { services[$0] }
                    ?? line.responseID.flatMap { responses[$0] }.map { formTitle(of: $0, in: snapshot) }
                return [client.name, formatters.shortDate(line.since), line.text, origin ?? ""]
            }
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.date", "clientRecord.remember.note", "export.csv.origin"
        ].map(localized), rows: rows)
    }

    /// Every answer kept on the client, also of a field that is switched off or deleted.
    func clientFieldsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let rows = snapshot.clients.sorted(by: Self.byName).flatMap { client in
            (client.fieldEntries ?? []).map { [client.name, $0.name, words($0)] }
        }
        return CSVTable(header: [
            "export.csv.client", "recordField.place.client", "export.csv.answer"
        ].map(localized), rows: rows)
    }

    /// What a field about the client said before and after each change she kept from a form answer, oldest first.
    func clientFieldChangesTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let changes = snapshot.formResponses.flatMap { response in
            (response.fieldUpdates ?? []).map { (response: response, update: $0) }
        }
        .sorted { ($0.update.at, $0.update.key) < ($1.update.at, $1.update.key) }
        let rows = changes.map { change -> [String] in
            [
                names[change.response.clientID] ?? "", change.update.after.name,
                change.update.before.map(words) ?? "", words(change.update.after),
                formatters.shortDate(change.update.at), formTitle(of: change.response, in: snapshot)
            ]
        }
        return CSVTable(header: [
            "export.csv.client", "recordField.place.client", "beforeAfter.before", "beforeAfter.after",
            "export.csv.date", "formSend.form"
        ].map(localized), rows: rows)
    }

    /// Her own fields of each visit, with the client, the day and the service of its row in `records.csv`.
    func recordFieldsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        let rows = snapshot.records.sorted { $0.createdAt < $1.createdAt }.flatMap { record in
            (record.fieldEntries ?? []).map { entry in
                [
                    names[record.clientID] ?? "", formatters.shortDate(record.createdAt), record.serviceName,
                    entry.name, words(entry)
                ]
            }
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.date", "export.csv.service", "recordField.place.visit", "export.csv.answer"
        ].map(localized), rows: rows)
    }

    func aboutEntries(_ snapshot: ExportSnapshot) -> [ExportEntry] {
        [
            ExportEntry(name: "record_fields.csv", data: recordFieldsTable(snapshot).data),
            ExportEntry(name: "remembered.csv", data: rememberedTable(snapshot).data),
            ExportEntry(name: "client_fields.csv", data: clientFieldsTable(snapshot).data),
            ExportEntry(name: "client_field_changes.csv", data: clientFieldChangesTable(snapshot).data)
        ]
    }

    private func words(_ entry: RecordFieldEntry) -> String {
        RecordEntryText.text(entry, formatters: formatters, locale: locale)
    }
}
