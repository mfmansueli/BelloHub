//
//  FormLinkStatus.swift
//  BelloHub
//

import Foundation

/// The four statuses a sent form, consent or health form shows her (P6, D230, canvas formularios-fluxos-2026-12
/// lifecycle table): waiting for the client, an answer to review, kept in the record, or expired with nothing back. A
/// cancelled link has none: it leaves the list. Each is a word on the one shared chip (`FormLinkStatusChip`).
enum FormLinkStatus: String, CaseIterable, Identifiable, Sendable {
    case waiting
    case toReview
    case kept
    case expired

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .waiting: LocalizedStringResource("linkStatus.waiting", defaultValue: "Waiting")
        case .toReview: LocalizedStringResource("linkStatus.toReview", defaultValue: "To review")
        case .kept: LocalizedStringResource("linkStatus.kept", defaultValue: "Kept")
        case .expired: LocalizedStringResource("linkStatus.expired", defaultValue: "Expired")
        }
    }
}
