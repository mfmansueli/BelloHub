//
//  ConsentPageRules.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// How her consent document becomes pages (D227, D229), with no IO: at most `maxPages` pages, each drawn to fit
/// `maxSide` pixels on its long side and saved as a JPEG of at most `maxBytes`, trying lower qualities in turn. The
/// server's `CONSENT` limits (firebase/functions/src/config/limits.ts) are the same numbers.
enum ConsentPageRules {
    static let maxPages = 10
    static let maxSide: CGFloat = 1600
    static let maxBytes = 600 * 1024
    /// The server's `CONSENT.pagesPerCall`: pages sent together in one `putConsentPages`.
    static let pagesPerCall = 4
    /// The server's `CONSENT.fileNameChars`.
    static let maxFileNameCharacters = 120
    /// JPEG qualities tried in turn until a page fits `maxBytes`.
    static let qualities: [CGFloat] = [0.8, 0.7, 0.6, 0.5, 0.4, 0.3]

    /// The pixel size a page is drawn at: its own shape, the long side at most `maxSide`, never enlarged, at least
    /// one pixel each way.
    static func pixelSize(for size: CGSize) -> CGSize {
        guard size.width > 0, size.height > 0 else { return CGSize(width: 1, height: 1) }
        let scale = min(1, maxSide / max(size.width, size.height))
        return CGSize(width: max(1, (size.width * scale).rounded()), height: max(1, (size.height * scale).rounded()))
    }

    /// Whether a document of this many pages can be a consent (one page at least).
    static func accepts(pageCount: Int) -> Bool {
        (1...maxPages).contains(pageCount)
    }

    /// The file's name as the client's page may show it: trimmed, at most `maxFileNameCharacters`; nil when empty.
    static func publishedFileName(_ name: String) -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : String(trimmed.prefix(maxFileNameCharacters))
    }

    /// The pages to send in each `putConsentPages` call, in order.
    static func batches<Page>(_ pages: [Page]) -> [[Page]] {
        stride(from: 0, to: pages.count, by: pagesPerCall).map {
            Array(pages[$0..<min($0 + pagesPerCall, pages.count)])
        }
    }
}
