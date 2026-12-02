//
//  CameraTipSetup.swift
//  BelloHub
//

import TipKit

/// Turns TipKit on for the camera's one tip (D143h). What TipKit keeps (whether the tip was shown) stays on this
/// iPhone; no iCloud container is given to it. A UI test sees no tip unless it asks for it (`-uiCameraState tip`),
/// and then from a clean start.
@MainActor
enum CameraTipSetup {
    private static var isDone = false

    static func configure(options: LaunchOptions) {
        guard !isDone else { return }
        isDone = true
        #if DEBUG
        if options.isUITesting {
            guard ScriptedCameraState(option: options.uiCameraState).contains(.tip) else { return }
            try? Tips.resetDatastore()
        }
        #endif
        // A tip that cannot be set up is only a tip she does not see.
        try? Tips.configure([.displayFrequency(.immediate)])
    }
}
