//
//  SessionPlanView.swift
//  BelloHub
//

import SwiftUI

/// 4.8 SessionPlan, pushed as `AgendaRoute.sessionPlan` or `ClientsRoute.sessionPlan`: one treatment plan of a
/// client, or a new one when `planID` is nil. It reads the Services from the environment and hands them to
/// `SessionPlanContentView`, which owns the ViewModel.
struct SessionPlanView: View {
    let clientID: UUID
    let planID: UUID?
    @Environment(VaultService.self) private var vault
    @Environment(AppointmentService.self) private var appointments
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts

    init(clientID: UUID, planID: UUID? = nil) {
        self.clientID = clientID
        self.planID = planID
    }

    var body: some View {
        SessionPlanContentView(
            clientID: clientID, planID: planID, vault: vault, appointments: appointments, profile: profile,
            toasts: toasts
        )
    }
}

#if DEBUG
#Preview {
    AppointmentPreviewHost { world in
        NavigationStack { SessionPlanView(clientID: world.client) }
    }
}
#endif
