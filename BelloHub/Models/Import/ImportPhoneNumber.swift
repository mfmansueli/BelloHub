//
//  ImportPhoneNumber.swift
//  BelloHub
//

import Foundation

/// A phone number as the source wrote it, with whether the source says it is a mobile (the number WhatsApp uses).
struct ImportPhoneNumber: Hashable, Sendable {
    let raw: String
    let isMobile: Bool

    init(_ raw: String, isMobile: Bool = false) {
        self.raw = raw
        self.isMobile = isMobile
    }
}
