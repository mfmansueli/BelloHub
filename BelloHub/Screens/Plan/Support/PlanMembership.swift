//
//  PlanMembership.swift
//  BelloHub
//

import Foundation

/// What her member card says (D178, More › Your plan with Pro): the plan's period for its pill, and one line with
/// since when she is a member and when the plan renews or ends ("Member since December 2026 · Renews on Dec 4,
/// 2027"). While Apple retries a failed payment with access kept (grace period) the line says to update the payment
/// instead. Pure, so every case is tested.
struct PlanMembership: Equatable, Sendable {
    enum Renewal: Equatable, Sendable {
        case renews(Date)
        case ends(Date)
        /// The last payment failed; access stays while she fixes it.
        case paymentProblem
    }

    let period: PlanPeriod
    let since: Date?
    let renewal: Renewal?

    /// Nil without an active plan.
    init?(state: SubscriptionState, since: Date?) {
        switch state {
        case .active(let period, let expiresAt, let willRenew):
            self.period = period
            renewal = expiresAt.map { willRenew ? .renews($0) : .ends($0) }
        case .inGracePeriod(let period, _):
            self.period = period
            renewal = .paymentProblem
        case .unknown, .none, .paymentIssue, .revoked:
            return nil
        }
        self.since = since
    }

    /// The card's last line in `locale` and `timeZone`; nil when there is nothing to say.
    func detail(locale: Locale, timeZone: TimeZone = .current) -> String? {
        if renewal == .paymentProblem {
            return String(localized: LocalizedStringResource("plan.status.grace.subtitle").localized(in: locale))
        }
        let formatters = Formatters(locale: locale, timeZone: timeZone, currencyCode: "EUR")
        var parts: [String] = []
        if let since {
            let month = since.formatted(
                Date.FormatStyle(locale: locale, calendar: formatters.calendar, timeZone: timeZone).month(.wide).year()
            )
            parts.append(String(localized: LocalizedStringResource(
                "plan.member.since", defaultValue: "Member since \(month)"
            ).localized(in: locale)))
        }
        switch renewal {
        case .renews(let date):
            let day = formatters.shortDate(date)
            parts.append(String(localized: LocalizedStringResource(
                "plan.member.renews", defaultValue: "Renews on \(day)"
            ).localized(in: locale)))
        case .ends(let date):
            let day = formatters.shortDate(date)
            parts.append(String(localized: LocalizedStringResource(
                "plan.member.ends", defaultValue: "Ends on \(day)"
            ).localized(in: locale)))
        case .paymentProblem, nil:
            break
        }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}
