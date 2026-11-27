//
//  ScannedPagesCombining.swift
//  BelloHub
//

import Foundation

/// Joins the pages of a scan into one PDF, kept as the consent's file (CLI-15).
protocol ScannedPagesCombining: Sendable {
    func pdf(from pages: [Data]) async throws -> Data
}
