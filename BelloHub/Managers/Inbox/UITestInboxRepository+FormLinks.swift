//
//  UITestInboxRepository+FormLinks.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// D132 in UI tests: a fixed 22-character token per form link, so a test can find the exact link; cancelling always
/// works.
extension UITestInboxRepository {
    func createFormLink(linkId: String, form: PublicForm?) async throws -> FormLinkAddress {
        let letters = linkId.filter { $0.isLetter || $0.isNumber }
        let token = String(("Form" + letters + String(repeating: "x", count: 22)).prefix(22))
        let url = BookingLink.defaultBaseURL.appending(path: "f").appending(path: token)
        return FormLinkAddress(url: url, expiresAt: Date().addingTimeInterval(FormLinkRules.lifetime))
    }

    func cancelFormLink(linkId: String) async throws {}
}
#endif
