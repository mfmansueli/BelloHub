//
//  SupportContact.swift
//  BelloHub
//

import Foundation

/// How she reaches a person: the support address and its `mailto:` link. Help (7.10) and the Locked screen's way out
/// (ENTRY-ACCOUNT-08) both use it, so it lives in Models.
enum SupportContact {
    /// D64: bellohub.app receives no mail (no MX record), so a person writes to the operator's own address, the one
    /// the legal notices give (`Config/Legal/operator.json`). A support address on the domain replaces it once the
    /// domain receives mail.
    static let email = LegalOperator.email

    /// `mailto:` with a subject in her language. The body stays empty so nothing of hers is pre-filled, except for
    /// Accessibility feedback, which fills in the device and settings she sees and can edit in Mail before sending.
    static func mailURL(subject: String, body: String? = nil) -> URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = email
        components.queryItems = [URLQueryItem(name: "subject", value: subject)]
            + (body.map { [URLQueryItem(name: "body", value: $0)] } ?? [])
        return components.url
    }

    /// The problem toast when no mail app took the link (an iPhone without Mail): the address stays on screen to copy
    /// (toasts.md E13, S65). One owner for every "Write to support" button; the key keeps the name TS-05 gave
    /// it on Locked.
    static var mailFailedText: String {
        String(interface: LocalizedStringResource(
            "toast.locked.mailFailed", defaultValue: "Couldn't open a mail app"
        ))
    }
}
