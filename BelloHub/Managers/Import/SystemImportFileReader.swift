//
//  SystemImportFileReader.swift
//  BelloHub
//

import Foundation
import UniformTypeIdentifiers

/// Reads the file the system's file importer returned, through `CoordinatedFileReading` (a file still in iCloud Drive
/// is downloaded first; the security-scoped access is opened for the read and closed right after), and the bytes are
/// copied out: nothing keeps the file or its path.
struct SystemImportFileReader: ImportFileReading {
    /// A spreadsheet of tens of thousands of clients is a few megabytes; anything near this size is not a client list.
    static let maximumBytes = 20 * 1_024 * 1_024

    var files: any CoordinatedFileReading = CoordinatedFileReader()

    var allowedContentTypes: [UTType] { [.commaSeparatedText, .tabSeparatedText, .plainText] }

    func readText(at url: URL) async throws -> String {
        try await files.read(url) { url in
            if let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > Self.maximumBytes {
                throw ImportFileError.tooLarge
            }
            guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else {
                throw ImportFileError.unreadable
            }
            guard data.count <= Self.maximumBytes else { throw ImportFileError.tooLarge }
            return ImportTextDecoder.decode(data)
        }
    }
}
