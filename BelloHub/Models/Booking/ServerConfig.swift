//
//  ServerConfig.swift
//  BelloHub
//

import Foundation

/// Where this build talks to: the functions it calls, the web address of her booking page, the Firebase project whose
/// Firestore the inbox reads and the client options file of that project. All four come from `Config/App.xcconfig`
/// through the Info.plist, per configuration, so no screen holds an address, a custom domain later is a one-line
/// change (D54) and Release can move to a production project in one change (D78: today every configuration uses the
/// dev project `bello-hub`).
struct ServerConfig: Equatable, Sendable {
    /// `https://europe-west1-<project>.cloudfunctions.net`: a function lives at `<base>/<name>`.
    let functionsBaseURL: URL
    /// `https://bellohub.app`: her link is `<base>/<slug>`.
    let webBaseURL: URL
    /// The Firebase project whose Firestore the inbox reads (`bookings`, `rescheduleRequests`, `waitlist`,
    /// `inbox/{uid}/items`), under the same rules as the SDK would.
    let projectID: String
    /// The name (without `.plist`) of the bundled Firebase client options of that project, read by
    /// `FirebaseBootstrap`.
    let firebaseOptionsFile: String

    static let functionsKey = "BelloFunctionsBaseURL"
    static let webKey = "BelloWebBaseURL"
    static let projectKey = "BelloFirebaseProjectID"
    static let optionsFileKey = "BelloFirebaseOptionsFile"

    /// The placeholder `Config/App.xcconfig` holds for the production project until the owner sends it (D78). It is
    /// never a value: a build setting that resolves to it is treated as missing here, and
    /// `scripts/check-backend-config.sh` fails the checks before such a build is used.
    static let unsetProductionProject = "PRODUCTION_PROJECT_NOT_SET"

    /// Used only when the Info.plist has no usable value (a broken build setting must not crash the app or invent a
    /// domain we do not own): the dev project of D43/D54.
    static let fallback = ServerConfig(
        functionsBaseURL: URL(string: "https://europe-west1-bello-hub.cloudfunctions.net") ?? URL(filePath: "/"),
        webBaseURL: URL(string: "https://bellohub.app") ?? URL(filePath: "/"),
        projectID: "bello-hub",
        firebaseOptionsFile: "GoogleService-Info-Dev"
    )

    /// What this build was configured with.
    static let current = ServerConfig(info: Bundle.main.infoDictionary ?? [:])

    init(
        functionsBaseURL: URL, webBaseURL: URL, projectID: String = "bello-hub",
        firebaseOptionsFile: String = "GoogleService-Info-Dev"
    ) {
        self.functionsBaseURL = functionsBaseURL
        self.webBaseURL = webBaseURL
        self.projectID = projectID
        self.firebaseOptionsFile = firebaseOptionsFile
    }

    /// Reads the keys of an Info.plist dictionary; a missing, malformed or placeholder value falls back one by one.
    init(info: [String: Any]) {
        functionsBaseURL = Self.url(info[Self.functionsKey]) ?? Self.fallback.functionsBaseURL
        webBaseURL = Self.url(info[Self.webKey]) ?? Self.fallback.webBaseURL
        projectID = Self.text(info[Self.projectKey]) ?? Self.fallback.projectID
        firebaseOptionsFile = Self.text(info[Self.optionsFileKey]) ?? Self.fallback.firebaseOptionsFile
    }

    /// The address of one function.
    func functionURL(_ name: String) -> URL {
        functionsBaseURL.appending(path: name)
    }

    /// `https://firestore.googleapis.com/v1/projects/<project>/databases/(default)/documents`: the REST root of the
    /// documents the owner may read (API.md section 8).
    var firestoreDocumentsURL: URL {
        (URL(string: "https://firestore.googleapis.com/v1/projects/") ?? URL(filePath: "/"))
            .appending(path: projectID).appending(path: "databases/(default)/documents")
    }

    private static func text(_ value: Any?) -> String? {
        guard let text = (value as? String)?.trimmingCharacters(in: .whitespaces), !text.isEmpty,
              !text.contains(unsetProductionProject)
        else { return nil }
        return text
    }

    private static func url(_ value: Any?) -> URL? {
        guard let text = text(value), let url = URL(string: text),
              url.scheme == "https" || url.scheme == "http", url.host() != nil
        else { return nil }
        return url
    }
}
