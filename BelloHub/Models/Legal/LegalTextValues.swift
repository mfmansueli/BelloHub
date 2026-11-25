//
//  LegalTextValues.swift
//  BelloHub
//

import Foundation

/// What fills the `{{PLACEHOLDERS}}` of a legal notice. The app's notices take `forNotice(_:webBaseURL:)`, where each
/// value has one owner; a value left nil (only in tests or a future placeholder) renders as pending.
struct LegalTextValues: Equatable, Sendable {
    var operatorName: String?
    var operatorEmail: String?
    var operatorAddress: String?
    var webBaseURL: String?
    var effectiveDate: String?

    init(
        operatorName: String? = nil, operatorEmail: String? = nil, operatorAddress: String? = nil,
        webBaseURL: String? = nil, effectiveDate: String? = nil
    ) {
        self.operatorName = operatorName
        self.operatorEmail = operatorEmail
        self.operatorAddress = operatorAddress
        self.webBaseURL = webBaseURL
        self.effectiveDate = effectiveDate
    }

    /// Every value of a bundled notice: the operator from `LegalOperator` (`Config/Legal/operator.json`), the booking
    /// site's address from the build (`ServerConfig.webBaseURL`, without a trailing slash, as the web build writes it)
    /// and the month the version took effect, in the notice's own language (`LegalEffectiveDate`).
    static func forNotice(_ text: LegalNoticeText, webBaseURL: URL) -> LegalTextValues {
        var address = webBaseURL.absoluteString
        while address.hasSuffix("/") { address.removeLast() }
        return LegalTextValues(
            operatorName: LegalOperator.name, operatorEmail: LegalOperator.email,
            operatorAddress: LegalOperator.address, webBaseURL: address,
            effectiveDate: LegalEffectiveDate.text(version: text.version, localization: text.localization)
        )
    }

    /// The value of a placeholder name (`OPERATOR_NAME`), or nil when it is unknown or not filled in.
    func value(for placeholder: String) -> String? {
        let found: String? = switch placeholder {
        case "OPERATOR_NAME": operatorName
        case "OPERATOR_EMAIL": operatorEmail
        case "OPERATOR_ADDRESS": operatorAddress
        case "WEB_BASE_URL": webBaseURL
        case "EFFECTIVE_DATE": effectiveDate
        default: nil
        }
        guard let found, !found.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return found
    }
}
