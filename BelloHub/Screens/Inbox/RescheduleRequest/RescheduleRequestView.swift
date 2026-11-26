//
//  RescheduleRequestView.swift
//  BelloHub
//

import SwiftUI

/// 2.11 RescheduleRequest, pushed with `AgendaRoute.rescheduleRequest` (from Alerts). It reads the Services from the
/// environment and hands them to `RescheduleRequestContentView`, which owns the ViewModel.
struct RescheduleRequestView: View {
    let requestID: String
    @Environment(BookingSyncService.self) private var sync
    @Environment(ProfileService.self) private var profile
    @Environment(AppointmentService.self) private var appointments
    @Environment(TimeBlockService.self) private var timeBlocks
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        RescheduleRequestContentView(
            viewModel: RescheduleRequestViewModel(
                requestID: requestID, sync: sync, appointments: appointments, timeBlocks: timeBlocks,
                toasts: toasts
            ),
            settings: CalendarSettings(profile: profile.profile)
        )
    }
}
