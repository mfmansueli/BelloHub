//
//  PlanStatusLine.swift
//  BelloHub
//

import Foundation

/// The one line under "Bello Hub PRO" on Plan's hero (D178): the only words that change with the door. The forms door
/// says forms are part of Pro, the registration limit says the free registrations are used up, and More says how many
/// are left (`PlanAllowance`). A plan that is not simply "none" says where it stands instead (checking, a failed
/// payment, a refund). An active plan has no line: it shows the member card. Pure, so each case is tested.
enum PlanStatusLine: Equatable, Sendable {
    case checking
    case paymentIssue
    case revoked
    case forms
    /// The free registrations are used up; `limit` is how many there were.
    case limitReached(limit: Int)
    /// More: the free registrations left, or the new clients who wait for the plan.
    case allowance(PlanAllowance)

    init?(door: PlanDoor, state: SubscriptionState, allowance: PlanAllowance?) {
        switch state {
        case .unknown: self = .checking
        case .paymentIssue: self = .paymentIssue
        case .revoked: self = .revoked
        case .active, .inGracePeriod: return nil
        case .none:
            switch door {
            case .forms: self = .forms
            case .registrationLimit: self = .limitReached(limit: RegistrationQuota.freeLimit)
            case .plan:
                guard let allowance else { return nil }
                self = .allowance(allowance)
            }
        }
    }

    /// The line in `locale` (a held value is formatted in it), the held one in her word for the people she serves.
    func text(locale: Locale, term: ClientTerm = .client) -> LocalizedStringResource {
        switch self {
        case .checking: "plan.status.checking"
        case .paymentIssue: "plan.status.paymentIssue"
        case .revoked: "plan.status.revoked"
        case .forms: "plan.door.forms"
        case .limitReached(let limit):
            LocalizedStringResource("plan.door.limit", defaultValue: "Your \(limit) free registrations are used up")
        case .allowance(let allowance): allowance.captionText(locale: locale, term: term)
        }
    }
}
