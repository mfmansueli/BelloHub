//
//  HealthDebugRoute.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// `-uiRoute health`, `formTemplates`, `treatmentFlow`, `recordHistory`, `aiSettings` and `photoPost`: shows one of the screens
/// directly, in its own stack, so a UI test can drive it before the tab that pushes it is wired in. DEBUG only; it
/// never ships.
struct HealthDebugRoute: View {
    let route: String

    var body: some View {
        if route == "treatmentFlow" {
            // Presented full screen, like in the app, so closing it can be seen.
            TreatmentFlowDebugRoute()
        } else if route == "photoPost" {
            PhotoPostDebugRoute()
        } else {
            NavigationStack {
                switch route {
                case "formTemplates": FormTemplatesView()
                case "recordHistory": RecordHistoryView(clientID: UITestSeeding.healthClientID)
                case "aiSettings": AISettingsView()
                default: ClientHealthView(clientID: UITestSeeding.healthClientID)
                }
            }
        }
    }
}
#endif
