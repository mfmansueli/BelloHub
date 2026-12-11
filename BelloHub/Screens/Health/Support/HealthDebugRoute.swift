//
//  HealthDebugRoute.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// `-uiRoute health`, `healthAnswer`, `formTemplates`, `treatmentFlow`, `recordHistory`, `aiSettings` and `photoPost`:
/// shows one of the screens directly, in its own stack, so a UI test can drive it without the tabs. `health` is the
/// seeded client's record on Documents, where her papers live since the folder went (D173); `healthAnswer` is the
/// answer page of the seeded adult health form (`-uiHealthForms`). DEBUG only; it never ships.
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
                case "lockedVisit": VisitDetailView(recordID: RecordUITestSeeding.lockedRecordID)
                case "aiSettings": AISettingsView()
                case "healthAnswer":
                    ClientAnswerView(
                        clientID: UITestSeeding.healthClientID, answer: .healthForm(HealthFormUITestSeeding.adultFormID)
                    )
                default: ClientRecordScreen(clientID: UITestSeeding.healthClientID, section: .documents)
                }
            }
        }
    }
}
#endif
