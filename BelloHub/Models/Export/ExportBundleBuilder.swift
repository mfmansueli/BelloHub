//
//  ExportBundleBuilder.swift
//  BelloHub
//

import Foundation

/// Turns a vault snapshot into the files of the export: `clients.csv`, `appointments.csv`, `records.csv`, the
/// summary the PDF is rendered from, the rest of her account (+Account, PRIV-04), and the photos when asked.
/// Column names are localized through the catalog;
/// values use `Formatters` for dates and money, so her spreadsheet reads in her language. Pure: no IO, fixed `now`.
struct ExportBundleBuilder: Sendable {
    let formatters: Formatters
    let locale: Locale
    let now: Date

    // MARK: - Tables

    func clientsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let tagNames = Dictionary(uniqueKeysWithValues: snapshot.tags.map { ($0.id, $0.name) })
        let visitsByClient = Dictionary(grouping: snapshot.appointments.filter { $0.status == .completed },
                                        by: \.clientID)
        let rows = snapshot.clients.sorted(by: Self.byName).map { client -> [String] in
            let lastVisit = visitsByClient[client.id]?.map(\.startsAt).max()
            return [
                client.name,
                client.phoneE164 ?? "",
                client.email ?? "",
                client.birthday.map(Self.birthdayText) ?? "",
                client.tagIDs.compactMap { tagNames[$0] }.joined(separator: "; "),
                formatters.number(visitsByClient[client.id]?.count ?? 0),
                lastVisit.map(formatters.shortDate) ?? "",
                remembered(of: client),
                client.allergies.joined(separator: "; "),
                client.sensitivities.joined(separator: "; "),
                client.preferences.joined(separator: "; "),
                client.recurringRequests.joined(separator: "; "),
                client.isArchived ? text("export.csv.yes") : text("export.csv.no"),
                formatters.shortDate(client.createdAt)
            ]
        }
        return CSVTable(header: [
            "export.csv.name", "export.csv.phone", "export.csv.email", "export.csv.birthday", "export.csv.tags",
            "export.csv.visits", "export.csv.lastVisit", "export.csv.importantNote", "export.csv.allergies",
            "export.csv.sensitivities", "export.csv.preferences", "clientKnowledge.section.recurringRequests",
            "export.csv.archived", "export.csv.createdAt"
        ].map(text), rows: rows)
    }

    func appointmentsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNames(snapshot)
        let rows = snapshot.appointments.sorted { $0.startsAt < $1.startsAt }.map { appointment -> [String] in
            [
                names[appointment.clientID] ?? "",
                appointment.serviceName,
                // The options of the service as booked (D183), with their own minutes: the export holds everything.
                (appointment.serviceOptions ?? []).map { "\($0.name) (\(formatters.minutes($0.minutes)))" }
                    .joined(separator: "; "),
                formatters.shortDate(appointment.startsAt),
                formatters.time(appointment.startsAt, use24Hour: snapshot.profile?.use24Hour),
                formatters.minutes(appointment.totalMinutes),
                appointment.status.rawValue,
                appointment.origin.rawValue,
                appointment.privateNote ?? ""
            ]
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.service", "export.csv.options", "export.csv.date", "export.csv.time",
            "export.csv.duration", "export.csv.status", "export.csv.origin", "export.csv.note"
        ].map(text), rows: rows)
    }

    func recordsTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNames(snapshot)
        let rows = snapshot.records.sorted { $0.createdAt < $1.createdAt }.map { record -> [String] in
            [
                names[record.clientID] ?? "",
                formatters.shortDate(record.createdAt),
                record.serviceName,
                (record.addOns ?? []).joined(separator: "; "),
                record.technique ?? "",
                record.productsUsed.joined(separator: "; "),
                record.resultDetail ?? "",
                record.aftercare ?? "",
                record.notes ?? "",
                record.nextSessionSuggestion ?? ""
            ]
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.date", "export.csv.service", "appointment.addOns", "export.csv.technique",
            "export.csv.products", "export.csv.result", "export.csv.aftercare", "export.csv.notes",
            "export.csv.nextSession"
        ].map(text), rows: rows)
    }

    // MARK: - Summary (what the PDF prints)

    struct Summary: Equatable, Sendable {
        let title: String
        let lines: [String]
    }

    func summary(_ snapshot: ExportSnapshot) -> Summary {
        let name = snapshot.profile?.publicName ?? ""
        return Summary(
            title: text("export.pdf.title"),
            lines: [
                String(localized: LocalizedStringResource(
                    "export.pdf.business", defaultValue: "Business: \(name)"
                ).localized(in: locale)),
                String(localized: LocalizedStringResource(
                    "export.pdf.exportedOn", defaultValue: "Exported on \(formatters.dateTime(now))"
                ).localized(in: locale)),
                String(localized: LocalizedStringResource(
                    "export.pdf.counts",
                    defaultValue: """
                    \(snapshot.clients.count) clients, \(snapshot.appointments.count) appointments, \
                    \(snapshot.records.count) records
                    """
                ).localized(in: locale)),
                text("export.pdf.privacy")
            ]
        )
    }

    // MARK: - Entries

    /// The archive's files, the PDF given by the caller (rendering is IO). Photos go under `photos/<client>/`.
    func entries(_ snapshot: ExportSnapshot, pdf: Data, contents: ExportContents) -> [ExportEntry] {
        var entries = [
            ExportEntry(name: "clients.csv", data: clientsTable(snapshot).data),
            ExportEntry(name: "appointments.csv", data: appointmentsTable(snapshot).data),
            ExportEntry(name: "records.csv", data: recordsTable(snapshot).data),
            ExportEntry(name: "summary.pdf", data: pdf)
        ] + aboutEntries(snapshot) + accountEntries(snapshot) + formEntries(snapshot)
        if contents.includesPhotos {
            let names = clientNames(snapshot)
            // One formatter for every photo: building one per photo cost more than the name it formats.
            let stamps = ISO8601DateFormatter()
            for (photo, data) in snapshot.photos {
                let folder = Self.fileSafe(names[photo.clientID] ?? photo.clientID.uuidString)
                let stamp = stamps.string(from: photo.takenAt).replacingOccurrences(of: ":", with: "-")
                entries.append(ExportEntry(
                    name: "photos/\(folder)/\(stamp)-\(photo.kind.rawValue).jpg", data: data.image
                ))
            }
            entries += avatarPhotoEntries(snapshot, names: names)
        }
        return entries
    }

    /// A client's avatar photo sits in her photo folder; hers sits at the top of `photos/`. The whole photo kept for
    /// reframing (PHOTO-2) sits next to it as `profile-photo-original.jpg`. File names stay in English, like every
    /// other name in the archive, so another app can find them.
    private func avatarPhotoEntries(_ snapshot: ExportSnapshot, names: [UUID: String]) -> [ExportEntry] {
        snapshot.avatarPhotos.flatMap { photo, data in
            let folder = photo.ownerID == snapshot.profile?.id
                ? "photos" : "photos/\(Self.fileSafe(names[photo.ownerID] ?? photo.ownerID.uuidString))"
            var entries = [ExportEntry(name: "\(folder)/profile-photo.jpg", data: data.image)]
            if let original = snapshot.avatarOriginals[photo.ownerID] {
                entries.append(ExportEntry(name: "\(folder)/profile-photo-original.jpg", data: original))
            }
            return entries
        }
    }

    /// `bellohub-export-2026-10-09.zip`.
    func archiveName() -> String {
        let day = now.formatted(Date.ISO8601FormatStyle(timeZone: formatters.timeZone).year().month().day())
        return "bellohub-export-\(day).zip"
    }

    // MARK: - Helpers

    private func clientNames(_ snapshot: ExportSnapshot) -> [UUID: String] {
        Dictionary(uniqueKeysWithValues: snapshot.clients.map { ($0.id, $0.name) })
    }

    /// Her note as she wrote it, then each line she remembers always with the day it has been true since.
    private func remembered(of client: Client) -> String {
        let note = client.importantNote.map { [$0] } ?? []
        let lines = RememberedLines.dated(of: client).map {
            "\($0.text) · \($0.sinceText(formatters: formatters, locale: locale))"
        }
        return (note + lines).joined(separator: "\n")
    }

    private func text(_ key: String.LocalizationValue) -> String {
        String(localized: LocalizedStringResource(key, locale: locale))
    }

    /// `1990-05-14` or `--05-14` when the year is unknown: ISO, so another app can read it back.
    static func birthdayText(_ birthday: Birthday) -> String {
        let monthDay = String(format: "%02d-%02d", birthday.month, birthday.day)
        return birthday.year.map { "\($0)-\(monthDay)" } ?? "--\(monthDay)"
    }

    static func byName(_ lhs: Client, _ rhs: Client) -> Bool {
        lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
    }

    /// A folder name from a client name: letters, digits, spaces and dashes only.
    static func fileSafe(_ name: String) -> String {
        let allowed = name.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) || $0 == " " || $0 == "-" }
        let cleaned = String(String.UnicodeScalarView(allowed)).trimmingCharacters(in: .whitespaces)
        return cleaned.isEmpty ? "client" : cleaned
    }
}
