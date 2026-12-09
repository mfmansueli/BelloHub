//
//  ConsentVersionRules.swift
//  BelloHub
//

import Foundation

/// Who signed which version of one of her consents (D228, canvas A24a, A24b, F15b), with no IO. A signature is a
/// consent link answered; each client counts once, with the last version they signed. "New version" shows beside a
/// client whose last signature is on a version older than one she saved asking them to sign again
/// (`FormConsentText.asksSignedAgain`); the old signature stays kept with what it signed.
enum ConsentVersionRules {
    /// The answered links of this consent, by version.
    static func signatures(_ links: [FormLink], formID: UUID) -> [Int: [FormLink]] {
        Dictionary(grouping: answered(links, formID: formID)) { version(of: $0) ?? 0 }
    }

    /// Each client's last signature of this consent: the answered link on the highest version, the latest on a tie.
    static func lastSigned(_ links: [FormLink], formID: UUID) -> [UUID: FormLink] {
        Dictionary(answered(links, formID: formID).map { ($0.clientID, $0) }) { lhs, rhs in
            let left = (version(of: lhs) ?? 0, lhs.answeredAt ?? .distantPast)
            let right = (version(of: rhs) ?? 0, rhs.answeredAt ?? .distantPast)
            return left >= right ? lhs : rhs
        }
    }

    /// How many clients signed only versions older than `version` (A24a: "8 clients signed version 2").
    static func signedEarlier(than version: Int, links: [FormLink], formID: UUID) -> Int {
        lastSigned(links, formID: formID).values.count { (self.version(of: $0) ?? 0) < version }
    }

    /// F15b: a client who last signed `signedVersion` is asked for a newer one: a later version asks again.
    static func asksNewSignature(signedVersion: Int, versions: [CustomForm]) -> Bool {
        versions.contains { $0.version > signedVersion && $0.consent?.asksSignedAgain == true }
    }

    static func version(of link: FormLink) -> Int? {
        guard case .custom(_, let version) = link.target else { return nil }
        return version
    }

    private static func answered(_ links: [FormLink], formID: UUID) -> [FormLink] {
        links.filter { link in
            guard link.answeredAt != nil, case .custom(let id, _) = link.target else { return false }
            return id == formID
        }
    }
}
