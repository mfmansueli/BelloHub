//
//  FormImportSource.swift
//  BelloHub
//

import Foundation

/// Where her own form comes from (plan section F1): the pages of a scan, a photo from her library, or a file (PDF or
/// Word) from Files, iCloud Drive or a WhatsApp download.
enum FormImportSource: Sendable {
    /// Scanned pages or a photo, as image data.
    case images([Data])
    /// A file the file importer returned (security-scoped).
    case file(URL)
}
