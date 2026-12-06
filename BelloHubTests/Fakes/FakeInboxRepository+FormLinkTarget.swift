//
//  FakeInboxRepository+FormLinkTarget.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

extension FakeInboxRepository {
    /// How a form link's write names what it published: "health", "<formID>v<version>", "consent<id>v<version>".
    static func target(of content: FormLinkContent) -> String {
        switch content {
        case .health: "health"
        case .form(let form): "\(form.formID.uuidString.lowercased())v\(form.version)"
        case .consent(let consent): "consent\(consent.consentID.uuidString.lowercased())v\(consent.version)"
        }
    }
}
