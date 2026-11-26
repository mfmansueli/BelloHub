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

    @Test("A missing, empty or malformed value falls back one by one", arguments: [
        nil, "", "   ", "not a url", "ftp://example.com", "https://", "/relative/path"
    ] as [String?])
    func fallsBack(value: String?) {
        var info: [String: Any] = [ServerConfig.functionsKey: "https://europe-west1-demo.cloudfunctions.net"]
        if let value { info[ServerConfig.webKey] = value }
        let config = ServerConfig(info: info)
        #expect(config.webBaseURL == ServerConfig.fallback.webBaseURL)
        #expect(config.functionsBaseURL.host() == "europe-west1-demo.cloudfunctions.net")
    }

    @Test("The production placeholder is never used as a value: each key falls back to the dev project (D78)")
    func placeholderFallsBack() {
        let unset = ServerConfig.unsetProductionProject
        let config = ServerConfig(info: [
            ServerConfig.functionsKey: "https://europe-west1-\(unset).cloudfunctions.net",
            ServerConfig.projectKey: unset,
            ServerConfig.optionsFileKey: "GoogleService-Info-\(unset)"
        ])
        #expect(config == ServerConfig(
            functionsBaseURL: ServerConfig.fallback.functionsBaseURL, webBaseURL: ServerConfig.fallback.webBaseURL,
            projectID: ServerConfig.fallback.projectID, firebaseOptionsFile: ServerConfig.fallback.firebaseOptionsFile
        ))
    }

    @Test("A function lives at the base address plus its name")
    func functionURL() {
        let config = ServerConfig(info: [ServerConfig.functionsKey: "https://example.test"])
        #expect(config.functionURL("publishProfile").absoluteString == "https://example.test/publishProfile")
    }

    @Test("This build is configured with the dev project bello-hub (D54, D78), not a hard-coded domain")
    func buildSettings() {
        let info = Bundle.main.infoDictionary ?? [:]
        let keys = [
            ServerConfig.functionsKey, ServerConfig.webKey, ServerConfig.projectKey, ServerConfig.optionsFileKey
        ]
        for key in keys {
            let value = info[key] as? String ?? ""
            #expect(!value.isEmpty, "\(key) is missing from the built Info.plist")
            #expect(!value.contains(ServerConfig.unsetProductionProject), "\(key) uses the production placeholder")
        }
        let current = ServerConfig.current
        #expect(current.webBaseURL.absoluteString == "https://bellohub.app")
        #expect(current.projectID == "bello-hub")
        #expect(current.functionsBaseURL.absoluteString == "https://europe-west1-bello-hub.cloudfunctions.net")
        #expect(current.firebaseOptionsFile == "GoogleService-Info-Dev")
    }

    @Test("The functions address follows the project id")
    func functionsFollowTheProject() {
        let current = ServerConfig.current
        #expect(current.functionsBaseURL.host() == "europe-west1-\(current.projectID).cloudfunctions.net")
    }
}
