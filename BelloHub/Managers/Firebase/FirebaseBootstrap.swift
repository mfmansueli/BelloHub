//
//  FirebaseBootstrap.swift
//  BelloHub
//

import FirebaseCore

/// The one place that starts the Firebase SDK, so the app entry point imports no SDK.
/// Pure infrastructure with no state, which is why it is a static entry point and not an
/// injected Service. There is no Analytics and no Crashlytics: no client text may leave
/// the phone through a telemetry SDK (docs/04-ARCHITECTURE.md section 8).
enum FirebaseBootstrap {
    /// Starts the SDK with the options file this configuration names (`ServerConfig.firebaseOptionsFile`,
    /// `BELLO_FIREBASE_OPTIONS_FILE` in Config/App.xcconfig), not the SDK's default `GoogleService-Info.plist`: today
    /// every configuration names bello-hub (D106), and a second project later is a build setting, not a code change. `GoogleServiceInfoTests` checks that the file exists and
    /// names the same project as `ServerConfig`.
    @MainActor
    static func configure(config: ServerConfig = .current) {
        guard FirebaseApp.app() == nil else { return }
        guard let path = Bundle.main.path(forResource: config.firebaseOptionsFile, ofType: "plist"),
              let options = FirebaseOptions(contentsOfFile: path)
        else {
            // A build without its options file cannot sign in or sync; stopping here names the cause instead of a
            // crash deep inside the SDK later. The tests and scripts/check-backend-config.sh catch it first.
            preconditionFailure("Missing Firebase options file \(config.firebaseOptionsFile).plist")
        }
        FirebaseApp.configure(options: options)
    }
}
