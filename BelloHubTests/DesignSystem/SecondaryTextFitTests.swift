//
//  SecondaryTextFitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing
import UIKit

/// Screen intros and section subtitles hold one line (COPY-1, D111, DESIGN.md "Secondary text"). The owner found the
/// descriptions too long; the rule is one line at the default size on an iPhone 15 Pro (393 pt minus the two 20 pt
/// gutters) in English and pt-BR, and within 1.3 lines in the other localizations, measured with the font they are
/// drawn in (DM Sans 13 pt, `Typography.footnote`). Arabic and Hindi are drawn in the system fallback fonts, which
/// this measure would not match, so the screenshots cover them (`SecondaryTextAuditUITests`).
/// `scripts/check-strings.sh` fails when a `ScreenIntro`, `SettingsSection` or `OnboardingStepLayout` subtitle key
/// in `Screens/` is missing here, or when this list names one the screens no longer show.
@Suite("Secondary text")
struct SecondaryTextFitTests {
    static let lineWidth: CGFloat = 353
    static let otherLocalizationsFactor: CGFloat = 1.3
    /// Held to one line: English, its British spelling and the second market.
    static let oneLineLocalizations: Set<AppLocalization> = [.en, .enGB, .ptBR]
    static let fallbackScriptLocalizations: Set<AppLocalization> = [.ar, .hi]

    static let oneLineKeys = [
        "addOns.subtitle", "availability.subtitle", "blockTime.intro", "bookingSettings.preview.subtitle",
        "cancelPolicy.free.subtitle", "cancelPolicy.grace.subtitle", "clientMerge.conflicts.intro",
        "clientMessage.subtitle.noNumber", "credentials.subtitle", "export.delivery.subtitle", "exportRecord.intro",
        "formTemplates.subtitle", "forms.archived.intro", "forms.intro", "import.mapping.subtitle", "import.sources.subtitle",
        "incident.intro",
        "languageRegion.section.currency.subtitle", "languageRegion.section.messages.subtitle",
        "languageRegion.section.timeZone.subtitle", "languageRegion.section.words.subtitle", "locked.subtitle",
        "messageClient.subtitle.noNumber", "noShowPolicy.action.tell.subtitle", "noShowPolicy.period.footer",
        "onb.about.subtitle", "onb.firstService.subtitle", "onb.profession.subtitle", "onb.ready.almost",
        "onb.workplace.subtitle", "organizePhotos.intro",
        "recordTemplate.intro.client", "recordTemplate.intro.visit", "savedAnswers.intro", "tags.intro",
        "products.subtitle", "quickReplies.subtitle",
        "personalization.rename.message",
        "recordHistory.correction.intro", "recordHistory.edit.intro", "recoveryKey.subtitle", "restoreKey.subtitle",
        "reuseVisit.intro", "runningLate.subtitle", "serviceCategories.subtitle", "sessionPlan.subtitle",
        "visitDay.intro", "visitDay.introLocked", "waitlist.subtitle", "waitlist.subtitle.none"
    ]

    @Test("Screen intros and section subtitles hold one line", arguments: AppLocalization.allCases)
    func oneLine(localization: AppLocalization) throws {
        guard !Self.fallbackScriptLocalizations.contains(localization) else { return }
        FontRegistry.registerAll()
        let descriptor = UIFontDescriptor(fontAttributes: [.family: FontRegistry.sansFamily])
        let font = UIFont(descriptor: descriptor, size: 13)
        try #require(font.familyName == FontRegistry.sansFamily, "DM Sans is not registered")
        let budget = Self.oneLineLocalizations.contains(localization)
            ? Self.lineWidth : Self.lineWidth * Self.otherLocalizationsFactor
        for key in Self.oneLineKeys {
            let text = Self.text(key, in: localization)
            let width = (text as NSString).size(withAttributes: [.font: font]).width
            #expect(width <= budget, "\(key) in \(localization.rawValue): \(Int(width)) pt, \(text)")
        }
    }

    private static func text(_ key: String, in localization: AppLocalization) -> String {
        var resource = LocalizedStringResource(String.LocalizationValue(key))
        resource.locale = localization.locale
        return String(localized: resource)
    }
}
