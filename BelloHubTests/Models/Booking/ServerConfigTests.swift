//
//  ServerConfigTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServerConfig")
struct ServerConfigTests {
    @Test("Every value is read from its Info.plist key")
    func readsAll() {
        let config = ServerConfig(info: [
            ServerConfig.functionsKey: "https://europe-west1-demo.cloudfunctions.net",
            ServerConfig.webKey: "https://demo.web.app",
            ServerConfig.projectKey: "demo",
            ServerConfig.optionsFileKey: "GoogleService-Info-Demo"
        ])
        #expect(config.functionsBaseURL.absoluteString == "https://europe-west1-demo.cloudfunctions.net")
        #expect(config.webBaseURL.absoluteString == "https://demo.web.app")
        #expect(config.projectID == "demo")
        #expect(config.firebaseOptionsFile == "GoogleService-Info-Demo")
    }

    @Test("A missing, empty, malformed or plain-http value falls back one by one", arguments: [
        nil, "", "   ", "not a url", "ftp://example.com", "http://example.com", "https://", "/relative/path"
    ] as [String?])
    func fallsBack(value: String?) {
        var info: [String: Any] = [ServerConfig.functionsKey: "https://europe-west1-demo.cloudfunctions.net"]
        if let value { info[ServerConfig.webKey] = value }
        let config = ServerConfig(info: info)
        #expect(config.webBaseURL == ServerConfig.fallback.webBaseURL)
        #expect(config.functionsBaseURL.host() == "europe-west1-demo.cloudfunctions.net")
    }

    @Test("An unexpanded build setting is not a value: it falls back like a missing one")
    func unexpandedSettingFallsBack() {
        // A build setting that Xcode did not expand reaches the Info.plist as "$(NAME)"; it is not a URL with a host.
        let config = ServerConfig(info: [ServerConfig.functionsKey: "$(BELLO_FUNCTIONS_BASE_URL)"])
        #expect(config.functionsBaseURL == ServerConfig.fallback.functionsBaseURL)
    }

    @Test("A function lives at the base address plus its name")
    func functionURL() {
        let config = ServerConfig(info: [ServerConfig.functionsKey: "https://example.test"])
        #expect(config.functionURL("publishProfile").absoluteString == "https://example.test/publishProfile")
    }

    @Test("This build is configured with bello-hub, the one project (D54, D106), not a hard-coded domain")
    func buildSettings() {
        let info = Bundle.main.infoDictionary ?? [:]
        let keys = [
            ServerConfig.functionsKey, ServerConfig.webKey, ServerConfig.projectKey, ServerConfig.optionsFileKey
        ]
        for key in keys {
            let value = info[key] as? String ?? ""
            #expect(!value.isEmpty, "\(key) is missing from the built Info.plist")
            #expect(!value.contains("$("), "\(key) holds an unexpanded build setting")
        }
        let current = ServerConfig.current
        #expect(current.webBaseURL.absoluteString == "https://bellohub.app")
        #expect(current.projectID == "bello-hub")
        #expect(current.functionsBaseURL.absoluteString == "https://europe-west1-bello-hub.cloudfunctions.net")
        #expect(current.firebaseOptionsFile == "GoogleService-Info-BelloHub")
        #expect(current == ServerConfig.fallback)
    }

    @Test("The functions address follows the project id")
    func functionsFollowTheProject() {
        let current = ServerConfig.current
        #expect(current.functionsBaseURL.host() == "europe-west1-\(current.projectID).cloudfunctions.net")
    }
}
