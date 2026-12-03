//
//  VisitsToCloseSection.swift
//  BelloHub
//

import SwiftUI

/// "Visits to close" in Alerts: past visits still marked as booked (`VisitsToClose`), one card each with
/// Mark completed, No-show and Cancel. It reads `AppointmentService` from the environment and hands it to
/// `VisitsToCloseContent`, which owns the ViewModel (a View cannot read the environment in its `init`).
struct VisitsToCloseSection: View {
    let visits: [Appointment]
    let clientNames: [UUID: String]
    let formatters: Formatters
    let now: Date
    let onNoShow: (UUID) -> Void
    let onCancel: (UUID) -> Void

    @Environment(AppointmentService.self) private var appointments
    @Environment(ToastService.self) private var toasts

    var body: some View {
        VisitsToCloseContent(
            viewModel: VisitsToCloseViewModel(appointments: appointments, toasts: toasts), visits: visits,
            clientNames: clientNames,
            formatters: formatters, now: now, onNoShow: onNoShow, onCancel: onCancel
        )
    }
}
