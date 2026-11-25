//
//  SupportContact.swift
//  BelloHub
//

import Foundation

/// How she reaches a person: the support address and its `mailto:` link. Help (7.10) and the Locked screen's way out
/// (ENTRY-ACCOUNT-08) both use it, so it lives in Models.
enum SupportContact {
    static let email = "support@bellohub.app"

    /// `mailto:` with a subject in her language; the body stays empty so nothing of hers is pre-filled.
    static func mailURL(subject: String) -> URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = email
        components.queryItems = [URLQueryItem(name: "subject", value: subject)]
        return components.url
    }
}
