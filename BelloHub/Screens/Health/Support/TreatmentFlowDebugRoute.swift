//
//  TreatmentFlowDebugRoute.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// "-uiRoute treatmentFlow": presents the treatment flow full screen over an empty page, as the app does, so a UI test
/// can see it close ("Done", "Finish later"). It opens with her first service already chosen, as from a booking;
/// "-uiAskService" leaves it to be chosen on the form. DEBUG only; it never ships.
struct TreatmentFlowDebugRoute: View {
    @State private var request: TreatmentFlowRequest?
    @Environment(VaultService.self) private var vault

    var body: some View {
        Palette.bg
            .ignoresSafeArea()
            .overlay {
                Text(verbatim: "Flow closed")
                    .font(Typography.body).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("treatmentFlow.debug.closed")
            }
            .treatmentFlow(item: $request)
            .task {
                let asks = ProcessInfo.processInfo.arguments.contains("-uiAskService")
                let service = asks ? nil : try? await vault.repository?.services().first
                request = TreatmentFlowRequest(clientID: UITestSeeding.healthClientID, serviceID: service?.id)
            }
    }
}
#endif
