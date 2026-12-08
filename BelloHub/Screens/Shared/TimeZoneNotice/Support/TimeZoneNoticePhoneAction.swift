//
//  TimeZoneNoticePhoneAction.swift
//  BelloHub
//

import Foundation

/// What the notice's iPhone choice does (D215, approved by the owner on 2026-12-08). The business zone comes only from
/// her business country's zones (`BusinessTimeZones`): when the iPhone's zone is one of them, "Use my iPhone's time
/// zone" saves it at once, as before; when it is not (she is travelling abroad), saving it would put her business in
/// another country, so the choice opens Language and region at the time zone row instead, where she picks from her
/// country's list. Pure, one owner for Home and Calendar.
enum TimeZoneNoticePhoneAction: Equatable, Sendable {
    /// The iPhone's zone is one of her country's: it becomes the business zone.
    case usePhoneZone
    /// It is not (or her country is unknown): Language and region opens at the time zone row.
    case chooseInLanguageRegion

    static func action(phoneZoneID: String, businessRegionCode: String?, regions: RegionCatalog) -> Self {
        let zones = regions.preset(for: businessRegionCode)?.timeZones ?? []
        return zones.contains(phoneZoneID) ? .usePhoneZone : .chooseInLanguageRegion
    }
}
