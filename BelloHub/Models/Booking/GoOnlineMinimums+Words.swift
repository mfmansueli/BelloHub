//
//  GoOnlineMinimums+Words.swift
//  BelloHub
//

import Foundation

/// How Home and Booking page name what her page still needs (D261): one place, so the Home card's list and the line of
/// a live page never disagree.
extension GoOnlineMinimums.Item {
    /// The row of the "Before going online" list that sets it (the two enums share their names).
    var readinessItem: BookingReadiness.Item? {
        BookingReadiness.Item(rawValue: rawValue)
    }

    /// What is missing, as a short noun for a list ("your address and your hours"): the place by her mode, and the
    /// services by the real reason (`servicesGap`).
    func noun(mode: WorkplaceMode?, servicesGap: GoOnlineMinimums.ServicesGap?) -> LocalizedStringResource {
        switch self {
        case .name: LocalizedStringResource("goOnline.missing.name", defaultValue: "your name")
        case .link: LocalizedStringResource("goOnline.missing.link", defaultValue: "your link")
        case .services where servicesGap == .noValue:
            LocalizedStringResource("goOnline.missing.prices", defaultValue: "your services' prices")
        case .services: LocalizedStringResource("goOnline.missing.services", defaultValue: "a service")
        case .hours: LocalizedStringResource("goOnline.missing.hours", defaultValue: "your hours")
        case .place where mode == .clientHomes:
            LocalizedStringResource("goOnline.missing.area", defaultValue: "the area you cover")
        case .place: LocalizedStringResource("goOnline.missing.address", defaultValue: "your address")
        }
    }

    /// The one line of a page already online that misses it (B6): the real reason. A live page is never taken offline
    /// by the minimums (D215).
    func liveReason(mode: WorkplaceMode?, servicesGap: GoOnlineMinimums.ServicesGap?) -> LocalizedStringResource {
        guard self == .services else {
            let missing = String(interface: noun(mode: mode, servicesGap: servicesGap))
            return LocalizedStringResource(
                "bookingSettings.live.needs", defaultValue: "Your page still needs \(missing)."
            )
        }
        return switch servicesGap {
        case .noValue:
            LocalizedStringResource(
                "bookingSettings.live.noValue",
                defaultValue: "Online, but no switched-on service has a price. Clients can't book."
            )
        case .allOff:
            LocalizedStringResource(
                "bookingSettings.live.allOff",
                defaultValue: "Online, but every service is switched off. Clients can't book."
            )
        case .noTime:
            LocalizedStringResource(
                "bookingSettings.live.noTime", defaultValue: "Online, but no service has a time. Clients can't book."
            )
        case .noServices, nil:
            LocalizedStringResource(
                "bookingSettings.live.noServices",
                defaultValue: "Online, but you have no services yet. Clients can't book."
            )
        }
    }
}
