//
//  PagePreview.swift
//  BelloHub
//

import Foundation

/// The answer of `createPagePreview` (D280): the address of her draft page in preview mode, `<web>/v/<token>`, and when
/// it stops opening (30 minutes). The token inside `url` is the only key: never logged, never shared.
struct PagePreview: Decodable, Equatable, Sendable {
    let url: URL
    let expiresAt: Date
}
