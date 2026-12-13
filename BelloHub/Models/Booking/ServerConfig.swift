//
//  ServerConfig.swift
//  BelloHub
//

import Foundation

/// Where this build talks to: the functions it calls, the web address of her booking page, the Firebase project whose
/// Firestore the inbox reads and the client options file of that project. All four come from `Config/App.xcconfig`
/// through the Info.plist, so no screen holds an address and a custom domain later is a one-line change (D54). Every
/// configuration uses `bello-hub`, the one Firebase project, production included (D106).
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

    /// Used only when the Info.plist has no usable value (a broken build setting must not crash the app or invent a
    /// domain we do not own): `bello-hub` and its domain (D54, D106).
    static let fallback = ServerConfig(
        functionsBaseURL: URL(string: "https://europe-west1-bello-hub.cloudfunctions.net") ?? URL(filePath: "/"),
        webBaseURL: URL(string: "https://bellohub.app") ?? URL(filePath: "/"),
        projectID: "bello-hub",
        firebaseOptionsFile: "GoogleService-Info-BelloHub"
    )

    /// What this build was configured with.
    static let current = ServerConfig(info: Bundle.main.infoDictionary ?? [:])

    init(
        functionsBaseURL: URL, webBaseURL: URL, projectID: String = "bello-hub",
        firebaseOptionsFile: String = "GoogleService-Info-BelloHub"
    ) {
        self.functionsBaseURL = functionsBaseURL
        self.webBaseURL = webBaseURL
        self.projectID = projectID
        self.firebaseOptionsFile = firebaseOptionsFile
    }

    /// Reads the keys of an Info.plist dictionary; a missing or malformed value falls back one by one.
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
        guard let text = (value as? String)?.trimmingCharacters(in: .whitespaces), !text.isEmpty else { return nil }
        return text
    }

    /// https only (SEC-30): App Transport Security refuses plain http, so an http value would break every call instead
    /// of falling back to the address we own.
    private static func url(_ value: Any?) -> URL? {
        guard let text = text(value), let url = URL(string: text),
              url.scheme == "https", url.host() != nil
        else { return nil }
        return url
    }
}
