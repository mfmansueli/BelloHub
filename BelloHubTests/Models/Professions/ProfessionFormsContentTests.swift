//
//  ProfessionFormsContentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the profession catalog gives the forms and consents (forms plan, "every profession"; D191; 12.5): the selfie
/// rule, the suggested word for the people she sees, the photo presets and the file suggestions.
@Suite("Profession catalog: forms content")
struct ProfessionFormsContentTests {
    /// D191, one value per profession.
    private let selfieRules: [ProfessionID: ConsentSelfieRule] = [.injectables: .required, .tattoo: .suggested]
    /// 12.5: "patients" for injectors and foot care, nothing for the others.
    private let clientTerms: [ProfessionID: ClientTerm] = [.injectables: .patient, .footcare: .patient]

    @Test("A catalog written before these keys reads as no selfie, clients, no presets and no file suggestions")
    func oldCatalog() throws {
        let entry = try #require(makeCatalog().entry(for: .esthetician))
        #expect(entry.consentSelfie == .off)
        #expect(entry.clientTerm == nil)
        #expect(entry.photoPresets.isEmpty && entry.fileSuggestions.isEmpty)
    }

    @Test("Unknown values read safely: no selfie, clients, and a photo count brought inside 1 to 4")
    func unknownValues() throws {
        let json = """
        {"localization": "en", "professions": [
          {"id": "other", "name": "Other", "plural": "professionals", "tags": [], "fields": [], "intake": [],
           "consentSelfie": "sometimes", "clientTerm": "customer",
           "photoPresets": [{"key": "a", "title": "A", "details": "a", "count": 9},
                            {"key": "b", "title": "B", "details": "b", "count": 0}, {"key": "c", "title": "C"}],
           "fileSuggestions": [{"key": "f", "title": "F", "details": "f"}]}]}
        """
        let entry = try #require(try ProfessionCatalog.decode(Data(json.utf8)).entry(for: .other))
        #expect(entry.consentSelfie == .off)
        #expect(entry.clientTerm == nil)
        #expect(entry.photoPresets.map(\.count) == [4, 1, 1])
        #expect(entry.photoPresets.last?.details == "")
        #expect(entry.fileSuggestions.map(\.key) == ["f"])
    }

    @Test("The selfie rule: required stays on, suggested starts on, off starts off")
    func selfieRule() {
        #expect(ConsentSelfieRule.required.startsOn && !ConsentSelfieRule.required.canSwitchOff)
        #expect(ConsentSelfieRule.suggested.startsOn && ConsentSelfieRule.suggested.canSwitchOff)
        #expect(!ConsentSelfieRule.off.startsOn && ConsentSelfieRule.off.canSwitchOff)
    }

    @Test("Several professions take the strictest rule; none takes off")
    func strictest() throws {
        #expect(ConsentSelfieRule.strictest([.off, .required, .suggested]) == .required)
        #expect(ConsentSelfieRule.strictest([.off, .suggested]) == .suggested)
        #expect(ConsentSelfieRule.strictest([]) == .off)
        let catalog = try ProfessionCatalog.loadBundled(localization: .en)
        #expect(catalog.consentSelfie(for: [.nail, .injectables]) == .required)
        #expect(catalog.consentSelfie(for: [.tattoo, .lash]) == .suggested)
        #expect(catalog.consentSelfie(for: [.nail]) == .off)
        #expect(catalog.consentSelfie(for: []) == .off)
    }

    // MARK: - The shipped files

    @Test("Every profession has D191's selfie rule and 12.5's word, in every language",
          arguments: AppLocalization.allCases)
    func rulesPerProfession(localization: AppLocalization) throws {
        let catalog = try ProfessionCatalog.loadBundled(localization: localization)
        #expect(catalog.entries.count == 13)
        for entry in catalog.entries {
            #expect(entry.consentSelfie == selfieRules[entry.id, default: .off], "\(localization) \(entry.id)")
            #expect(entry.clientTerm == clientTerms[entry.id], "\(localization) \(entry.id)")
        }
    }

    @Test("Presets and file suggestions have the same keys and counts as English, each worded",
          arguments: AppLocalization.allCases)
    func presetsMatchEnglish(localization: AppLocalization) throws {
        let english = try ProfessionCatalog.loadBundled(localization: .en)
        let catalog = try ProfessionCatalog.loadBundled(localization: localization)
        for (left, right) in zip(english.entries, catalog.entries) {
            #expect(left.photoPresets.map(\.key) == right.photoPresets.map(\.key), "\(localization) \(left.id)")
            #expect(left.photoPresets.map(\.count) == right.photoPresets.map(\.count), "\(localization) \(left.id)")
            #expect(left.fileSuggestions.map(\.key) == right.fileSuggestions.map(\.key), "\(localization) \(left.id)")
            for preset in right.photoPresets {
                #expect(!preset.title.isEmpty && preset.title.count <= 32, "\(localization) \(preset.key)")
                #expect(!preset.details.isEmpty && preset.details.count <= 160, "\(localization) \(preset.key)")
                #expect(ProfessionPhotoPreset.counts.contains(preset.count))
                #expect(preset.key.hasPrefix("\(right.id.rawValue)."))
            }
            for file in right.fileSuggestions {
                #expect(!file.title.isEmpty && file.title.count <= 32, "\(localization) \(file.key)")
                #expect(!file.details.isEmpty && file.details.count <= 160, "\(localization) \(file.key)")
                #expect(file.key.hasPrefix("\(right.id.rawValue)."))
            }
        }
    }

    @Test("The plan's presets: waxing, massage and Other suggest no photo; every other profession does")
    func whichProfessionsHavePresets() throws {
        let catalog = try ProfessionCatalog.loadBundled(localization: .en)
        let withoutPhotos: Set<ProfessionID> = [.waxing, .massage, .other]
        for entry in catalog.entries {
            #expect(entry.photoPresets.isEmpty == withoutPhotos.contains(entry.id), "\(entry.id)")
        }
        let withFiles = catalog.entries.filter { !$0.fileSuggestions.isEmpty }.map(\.id)
        #expect(withFiles == [.esthetician, .massage, .injectables, .footcare])
    }
}
