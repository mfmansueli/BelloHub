//
//  Service.swift
//  BelloHub
//

import Foundation

/// Something she offers. Contraindications warn and never block (D16); a patch test is a per-service setting.
struct Service: Identifiable, Hashable, Codable, Sendable, Positioned {
    let id: UUID
    var name: String
    var category: String
    var durationMinutes: Int
    /// Optional information, in the business currency. Only shown if `priceDisplay` says so.
    var priceAmount: Decimal?
    var priceDisplay: PriceDisplay
    /// Clients become due for a follow-up this many weeks after the service. Nil means none.
    var followUpWeeks: Int?
    var remindBeforeAfterPhotos: Bool
    var aftercareTemplate: String?
    /// D247, F18: her consent this service suggests before the visit (and ticks first when she sends). Only a
    /// suggestion; app-only, never published on her page. Nil when none, and ignored once that consent is archived.
    var suggestedConsentID: UUID?
    var isActive: Bool
    var position: Int
    /// Health-form answers that make this service unsuitable (pregnancy, isotretinoin in the last 6 months, ...).
    var contraindications: [String]
    var requiresPatchTest: Bool
    /// How long before the first visit the patch test is asked for.
    var patchTestHoursBefore: Int
    /// Prep, clean-up and processing time (D56). Nil for a service saved before D56 and for one with none.
    var timing: VisitTiming?
    /// The choices inside the service (D183), in her order by `position`. Nil or empty: a plain service, as before.
    var options: [ServiceOption]?
    /// How many options the client picks. Nil reads as `.one` (`ServiceOptionRules.choice(of:)`).
    var optionChoice: OptionChoice?
    /// A service or a package (D184). Nil reads as `.service`, so services saved before decode unchanged.
    var kind: ServiceKind?
    /// Set only on a package: its sessions and interval.
    var package: PackageTerms?

    /// The shape of a visit of this service: no extra time when she set none.
    var visitTiming: VisitTiming { timing ?? .noExtraTime }

    init(
        id: UUID = UUID(),
        name: String,
        category: String = "",
        durationMinutes: Int,
        priceAmount: Decimal? = nil,
        priceDisplay: PriceDisplay = .show,
        followUpWeeks: Int? = nil,
        remindBeforeAfterPhotos: Bool = false,
        aftercareTemplate: String? = nil,
        suggestedConsentID: UUID? = nil,
        isActive: Bool = true,
        position: Int = 0,
        contraindications: [String] = [],
        requiresPatchTest: Bool = false,
        patchTestHoursBefore: Int = 48,
        timing: VisitTiming? = nil,
        options: [ServiceOption]? = nil,
        optionChoice: OptionChoice? = nil,
        kind: ServiceKind? = nil,
        package: PackageTerms? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.durationMinutes = durationMinutes
        self.priceAmount = priceAmount
        self.priceDisplay = priceDisplay
        self.followUpWeeks = followUpWeeks
        self.remindBeforeAfterPhotos = remindBeforeAfterPhotos
        self.aftercareTemplate = aftercareTemplate
        self.suggestedConsentID = suggestedConsentID
        self.isActive = isActive
        self.position = position
        self.contraindications = contraindications
        self.requiresPatchTest = requiresPatchTest
        self.patchTestHoursBefore = patchTestHoursBefore
        self.timing = timing
        self.options = options
        self.optionChoice = optionChoice
        self.kind = kind
        self.package = package
    }
}
