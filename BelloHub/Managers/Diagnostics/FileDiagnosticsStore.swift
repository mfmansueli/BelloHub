//
//  FileDiagnosticsStore.swift
//  BelloHub
//

import Foundation

/// The kept problem reports as one JSON file in Application Support/Diagnostics, never backed up (the reports are
/// about this iPhone and this build) and protected until the first unlock like the vault (MetricKit can deliver
/// while the phone is locked). No file dates are read: each report carries the day it arrived, so no required-reason
/// API is involved (PrivacyInfo.xcprivacy).
struct FileDiagnosticsStore: DiagnosticsStoring {
    let fileURL: URL

    init(folder: URL? = nil) {
        let base = folder ?? URL.applicationSupportDirectory.appending(path: "Diagnostics", directoryHint: .isDirectory)
        fileURL = base.appending(path: "reports.json")
    }

    func load() -> [DiagnosticReport] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([DiagnosticReport].self, from: data)) ?? []
    }

    func save(_ reports: [DiagnosticReport]) throws {
        var folder = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(
            at: folder, withIntermediateDirectories: true,
            attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication]
        )
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try folder.setResourceValues(values)
        try JSONEncoder().encode(reports)
            .write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }
}
