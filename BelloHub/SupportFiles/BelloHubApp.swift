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
        // MetricKit delivers the previous day's problem reports at launch, before any view exists (LP-04).
        DiagnosticsService.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
