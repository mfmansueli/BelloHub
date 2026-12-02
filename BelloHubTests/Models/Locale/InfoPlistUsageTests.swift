//
//  InfoPlistUsageTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Every system permission the app asks for has its reason in the built Info.plist and in all fourteen localizations
/// (S12). A missing reason is not a review note: iOS ends the app the moment it asks (Apple Calendar had none until
/// S12).
@Suite("Info.plist usage descriptions")
struct InfoPlistUsageTests {
    /// One per permission API in the code: Face ID (`LocalAuthenticationBiometrics`), camera
    /// (`SystemPermissionProvider`, `AVCameraCapture`), contacts (`SystemContactsImporter`), calendar
    /// (`EventKitCalendarAccess`), adding to Photos (`PhotoLibraryManager`). Photos come in from `PhotosPicker`, which
    /// needs no permission.
    static let keys = [
        "NSFaceIDUsageDescription", "NSCameraUsageDescription", "NSContactsUsageDescription",
        "NSCalendarsFullAccessUsageDescription", "NSPhotoLibraryAddUsageDescription"
    ]

    /// Purpose strings for what this build does not do. The microphone waits for voice (D53, D83): a reason with no
    /// request behind it invites an App Review question (guideline 2.1), and the text would promise a feature. Photos
    /// is add-only (D143n): no reason to read it.
    static let absentKeys = [
        "NSMicrophoneUsageDescription", "NSSpeechRecognitionUsageDescription", "NSPhotoLibraryUsageDescription"
    ]

    @Test("The built Info.plist has every reason the app needs", arguments: keys)
    func presentInInfoPlist(key: String) {
        let value = Bundle.main.object(forInfoDictionaryKey: key) as? String
        #expect(!(value ?? "").isEmpty, "\(key) is missing from the app's Info.plist")
    }

    @Test("The built Info.plist asks for nothing the build does not do", arguments: absentKeys)
    func absentFromInfoPlist(key: String) {
        #expect(Bundle.main.object(forInfoDictionaryKey: key) == nil, "\(key) is in the Info.plist but nothing uses it")
    }

    @Test("Every reason is translated in all fourteen localizations", arguments: AppLocalization.allCases)
    func localized(localization: AppLocalization) throws {
        let path = try #require(
            Bundle.main.path(forResource: "InfoPlist", ofType: "strings", inDirectory: nil,
                             forLocalization: localization.rawValue),
            "no InfoPlist.strings for \(localization.rawValue)"
        )
        let table = try #require(NSDictionary(contentsOfFile: path) as? [String: String])
        for key in Self.keys {
            #expect(!(table[key] ?? "").isEmpty, "\(key) has no \(localization.rawValue) text")
        }
    }
}
