//
//  PhoneLauncher.swift
//  BelloHub
//

import Foundation
import UIKit

/// The real call: a `tel:` link handed to the system, which asks before dialing.
@MainActor
final class PhoneLauncher: PhoneLaunching {
    func call(_ phoneE164: String) async -> Bool {
        guard let url = Self.telURL(forE164: phoneE164) else { return false }
        return await UIApplication.shared.open(url)
    }

    /// `tel:+5511987654321` for a stored number; nil for anything else (`PhoneShape`), so a malformed value read from
    /// the vault never reaches the system. Pure, so it is tested without a phone.
    nonisolated static func telURL(forE164 phone: String) -> URL? {
        PhoneShape.linkDigits(of: phone).flatMap { URL(string: "tel:+\($0)") }
    }
}
