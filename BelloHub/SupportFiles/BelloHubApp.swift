//
//  BelloHubApp.swift
//  BelloHub
//

import SwiftUI

@main
struct BelloHubApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        FontRegistry.registerAll()
        FirebaseBootstrap.configure()
        preparePhoneEngine()
        // MetricKit delivers the previous day's problem reports at launch, before any view exists (LP-04).
        DiagnosticsService.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }

    private func preparePhoneEngine() {
        #if DEBUG
        // The first answer is one of the times it measures, so nothing may load the engine before it.
        if LaunchOptions.current.measuresPhoneEngine { return PhoneEngineMeasure.start() }
        #endif
        JSPhoneEngine.shared.prepare()
    }
}
