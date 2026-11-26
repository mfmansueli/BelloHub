//
//  GoogleServiceInfoTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("GoogleService-Info.plist")
struct GoogleServiceInfoTests {
    /// The options file this configuration names (`BELLO_FIREBASE_OPTIONS_FILE`), as `FirebaseBootstrap` reads it.
    private func options() throws -> [String: Any] {
        let name = ServerConfig.current.firebaseOptionsFile
        let url = try #require(
            Bundle.main.url(forResource: name, withExtension: "plist"), "\(name).plist is not bundled"
        )
        let data = try Data(contentsOf: url)
        return try #require(PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
    }

    /// Firebase rejects an app whose bundle ID differs from the one registered in the console.
    /// Changing the bundle ID without downloading a new plist fails here instead of at runtime.
    @Test("The bundled options file is registered for this app's bundle ID")
    func plistMatchesBundleIdentifier() throws {
        #expect(try options()["BUNDLE_ID"] as? String == Bundle.main.bundleIdentifier)
    }

    /// The SDK (Auth, Messaging) and the app's own REST reads (`ServerConfig.projectID`, the functions address) must
    /// talk to the same project; a production switch that changes one and not the other fails here (D78).
    @Test("The options file names the same project as ServerConfig")
    func plistMatchesServerConfig() throws {
        #expect(try options()["PROJECT_ID"] as? String == ServerConfig.current.projectID)
    }

    /// The SDK's default name is not bundled, so nothing can start Firebase without going through the configuration.
    @Test("No default GoogleService-Info.plist is bundled")
    func noDefaultPlist() {
        #expect(Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") == nil)
    }
}
