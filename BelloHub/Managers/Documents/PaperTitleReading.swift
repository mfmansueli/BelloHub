//
//  PaperTitleReading.swift
//  BelloHub
//

import Foundation

/// Reads the title printed at the top of a scanned sheet (D188 H2.4), on the iPhone and with no AI, so the signed
/// paper's name comes already filled in and she only checks it. Nil when nothing reads as a title.
protocol PaperTitleReading: Sendable {
    func title(ofPage page: Data) async -> String?
}
