//
//  OnboardingDraft.swift
//  BelloHub
//

import Foundation

/// Everything she has chosen so far in the setup, as plain values. Nothing is saved until the end: the draft
/// becomes a profile, services, tags and a record template in one step (`OnboardingBuilder`).
struct OnboardingDraft: Equatable, Codable, Sendable {
    var displayName = ""
    var businessName = ""
    var regionCode: String
    var timeZoneID: String
    var currencyCode: String
    var localization: AppLocalization
    var bookingLocaleIDs: [String]

    /// In the order she chose them; the first one names the workspace.
    var professions: [ProfessionID] = []
    var selectedServiceKeys: Set<String> = []
    /// The service a setup started before the list of services began with; it is still saved first. Never set any more.
    var firstServiceKey: String?
    /// Durations and prices of a setup started before the list, by key; read once (`OnboardingServiceMigration`).
    var serviceMinutes: [String: Int] = [:]
    var servicePrices: [String: Decimal] = [:]
    /// The services she created, newest first.
    var customServices: [DraftService] = []
    /// What she changed in suggested services, by key. Nil only in progress saved before the list of services. This and
    /// the two fields after it are optional, so that progress still reads.
    var serviceEdits: [String: SuggestionEdit]?
    /// Her own services she switched off without removing them.
    var switchedOffOwnServices: Set<UUID>?
    /// The country of the list she last saw, so the Services step says when it changed.
    var servicesRegionCode: String?
    /// The picks her new country does not suggest; nil when there is none.
    var droppedPicks: [DroppedPick]?
    /// A price she typed went with the old country's currency, and she was not told yet.
    var clearedPrices: Bool?
    var clientTerm: ClientTerm = .client
    /// She picked the word herself on the profession step, so it no longer follows her professions
    /// (`ClientTermSuggestion`). Optional, so progress saved before the suggestion still reads.
    var clientTermChosen: Bool?
    var vocabulary: [VocabularyTerm] = []
    var selectedTagKeys: Set<String> = []
    var customTags: [String] = []
    /// Record fields she changed from the catalog's default, keyed by `RecordFieldSetting.id`.
    var fieldOverrides: [String: Bool] = [:]
    /// Intake items she changed from the catalog's default, keyed by `IntakeSetting.id`.
    var intakeOverrides: [String: Bool] = [:]
    /// Profession whose record fields the Record step shows.
    var recordProfession: ProfessionID?
    /// "WhatsApp for clients" as she typed it on About you; nil while she has not touched the field (it then shows her
    /// sign-in phone). Optional, so progress saved before the field existed still reads.
    var clientWhatsApp: String?
    /// The country of the WhatsApp number, set with its first character: changing the business country later must not
    /// read the same text as another number. Nil until then: her sign-in phone's, else her business country.
    var clientWhatsAppRegionCode: String?
    /// She picked that country, or it came with the number. Nil in progress saved before the field had it.
    var clientWhatsAppCountryChosen: Bool?
    /// Where she sees clients (D115); nil until she chose (read as her place). Every field below is optional, so
    /// progress saved before D115 still reads.
    var workplaceMode: WorkplaceMode?
    /// The address of her place, from the address search; nil until she picked one.
    var location: BusinessLocation?
    /// The area she covers for home visits, as she typed it.
    var serviceArea: String?
    /// The link address she chose on Ready ("Change"); nil: the first suggestion from her names.
    var chosenSlug: String?

    init(preset: RegionPreset, timeZoneID: String, localization: AppLocalization) {
        self.regionCode = preset.code
        self.timeZoneID = timeZoneID
        self.currencyCode = preset.defaultCurrency
        self.localization = localization
        self.bookingLocaleIDs = preset.localizations
        self.serviceEdits = [:]
    }

    /// Moves the business to another region: its currency, its time zone (the phone's when the region uses it) and the
    /// languages its booking page offers. The business language stays as it is; changing it is `LanguageRegion` (7.2).
    mutating func changeRegion(to preset: RegionPreset, deviceTimeZoneID: String) {
        regionCode = preset.code
        currencyCode = preset.defaultCurrency
        timeZoneID = preset.timeZones.contains(deviceTimeZoneID)
            ? deviceTimeZoneID : (preset.timeZones.first ?? deviceTimeZoneID)
        bookingLocaleIDs = preset.localizations
    }

    /// The starting point from what the phone says about its owner: the business region is the device region (or the
    /// closest preset), the language is the closest of the fourteen, and the time zone is the phone's when the region
    /// uses it. She can change region and language later (7.2).
    ///
    /// A device region with no preset (the Netherlands) borrows the closest preset by language, but keeps its own
    /// currency and time zone (docs/16 section 1: "NL gets en-GB + EUR"): prices in pounds and London hours would be
    /// wrong from her first service.
    static func initial(
        regions: RegionCatalog, deviceRegion: String?, languageCode: String?, preferredLanguages: [String],
        deviceTimeZoneID: String
    ) -> OnboardingDraft {
        let preset = regions.preset(deviceRegion: deviceRegion, languageCode: languageCode)
        let localization = AppLocalization.resolve(preferredLanguages: preferredLanguages, regionCode: deviceRegion)
            ?? AppLocalization(rawValue: preset.defaultLocalization) ?? .en
        let hasOwnPreset = regions.preset(for: deviceRegion) != nil
        let timeZoneID = preset.timeZones.contains(deviceTimeZoneID) || (!hasOwnPreset && deviceRegion != nil)
            ? deviceTimeZoneID : (preset.timeZones.first ?? deviceTimeZoneID)
        var draft = OnboardingDraft(preset: preset, timeZoneID: timeZoneID, localization: localization)
        if !hasOwnPreset, let deviceRegion, let currency = RegionCatalog.currencyCode(forRegion: deviceRegion),
           Locale.commonISOCurrencyCodes.contains(currency) {
            draft.currencyCode = currency
        }
        return draft
    }
}
