//
//  HomeVisitToCloseRow.swift
//  BelloHub
//

import SwiftUI

/// The one visit to close on Home, closed in place (D162). It reads `AppointmentService` from the environment and hands
/// it to `HomeVisitToCloseContent`, which owns the ViewModel (a View cannot read the environment in its `init`).
struct HomeVisitToCloseRow: View {
    let visit: Appointment
    let clientName: String
    let startsOpen: Bool
    let formatters: Formatters
    let now: Date
    let onNoShow: (UUID) -> Void
    let onCancel: (UUID) -> Void

    @Environment(AppointmentService.self) private var appointments
    @Environment(ToastService.self) private var toasts

    var body: some View {
        HomeVisitToCloseContent(
            viewModel: VisitsToCloseViewModel(appointments: appointments, toasts: toasts), visit: visit,
            clientName: clientName, startsOpen: startsOpen, formatters: formatters, now: now, onNoShow: onNoShow,
            onCancel: onCancel
        )
    }
}
