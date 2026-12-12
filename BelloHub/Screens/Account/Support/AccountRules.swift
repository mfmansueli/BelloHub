//
//  AccountRules.swift
//  BelloHub
//

import Foundation

/// What the account form accepts (7.1). The same cleaning the setup applies to names, so a profile edited here reads
/// like one created there.
enum AccountRules {
    static let maxNameLength = 60

    enum NameIssue: Equatable, Sendable {
        case empty
        case tooLong
    }

    static func cleaned(_ text: String) -> String {
        String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxNameLength * 2))
    }

    static func nameIssue(_ text: String) -> NameIssue? {
        let name = cleaned(text)
        if name.isEmpty { return .empty }
        if name.count > maxNameLength { return .tooLong }
        return nil
    }

    /// The business name is optional; when given it has the same limit.
    static func businessNameIssue(_ text: String) -> NameIssue? {
        let name = cleaned(text)
        return name.count > maxNameLength ? .tooLong : nil
    }

    /// The live line of how her booking page names her (MR-A1), the same rule as the page's header (web
    /// `pageIdentity`, D119): her name and the business, or her name alone when there is no business name or it only
    /// repeats hers. Nil until she has a name.
    static func pageLine(name: String, business: String, hasPhoto: Bool) -> LocalizedStringResource? {
        let name = cleaned(name)
        let business = cleaned(business)
        guard !name.isEmpty else { return nil }
        guard !business.isEmpty, business.lowercased() != name.lowercased() else {
            return hasPhoto
                ? LocalizedStringResource(
                    "account.live.nameOnly", defaultValue: "On your page: \(name), with your photo."
                )
                : LocalizedStringResource(
                    "account.live.nameOnly.initials", defaultValue: "On your page: \(name), with your initials."
                )
        }
        return hasPhoto
            ? LocalizedStringResource(
                "account.live", defaultValue: "On your page: \(name) · \(business), with your photo."
            )
            : LocalizedStringResource(
                "account.live.initials", defaultValue: "On your page: \(name) · \(business), with your initials."
            )
    }

    /// Whether Account shows the "Sign-in phone" fact. Sign in with Apple gives no phone, so for her the row would only
    /// ever say "—" and read like something missing; the number clients reach is "WhatsApp for clients" (D62-1).
    static func showsSignInPhone(method: SignInMethod?, phoneE164: String?) -> Bool {
        let hasPhone = !(phoneE164?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        return hasPhone || method != .apple
    }

    /// Whether the delete sheet says that Apple keeps billing until she cancels (App Store guideline 5.1.1(v)): only
    /// with a plan; without one there is nothing to cancel and the line would only worry her.
    static func showsSubscriptionNotice(hasActivePlan: Bool) -> Bool {
        hasActivePlan
    }

    /// Whether the form holds something different from the stored profile.
    static func hasChanges(
        displayName: String, businessName: String, socialHandle: String, profile: ProfessionalProfile?
    ) -> Bool {
        guard let profile else { return false }
        return cleaned(displayName) != profile.displayName || cleaned(businessName) != profile.businessName
            || SocialHandle.normalized(socialHandle) != profile.socialHandle
    }

    /// The count the delete offer step says (ENTRY-04): only a known number above zero; none to cancel, or the server
    /// could not say, shows nothing.
    static func visitsToCancel(_ upcoming: Int?) -> Int? {
        guard let upcoming, upcoming > 0 else { return nil }
        return upcoming
    }

    /// The device count the delete confirmation says (L3, "That includes the 2 devices signed in to this account"):
    /// only a known number of two or more. One (this iPhone alone), none (no push token yet) or a server that could
    /// not say keeps the sentence without a number, which is true either way.
    static func devicesToErase(_ signedIn: Int?) -> Int? {
        guard let signedIn, signedIn >= 2 else { return nil }
        return signedIn
    }
}
