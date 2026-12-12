//
//  IPhoneCalendarView.swift
//  BelloHub
//

import SwiftUI

/// iPhone Calendar, as More opens it (MR-F2): reads the Services from the environment and hands them to
/// `IPhoneCalendarContentView`, which owns the ViewModel.
struct IPhoneCalendarView: View {
    @Environment(CalendarIntegrationService.self) private var calendar
    @Environment(NotificationSettingsService.self) private var notifications
    @Environment(ToastService.self) private var toasts

    var body: some View {
        IPhoneCalendarContentView(calendar: calendar, notifications: notifications, toasts: toasts)
    }
}

#if DEBUG
#Preview {
    NavigationStack { IPhoneCalendarView() }
        .environment(CalendarIntegrationService())
        .environment(NotificationSettingsService(permissions: PermissionService()))
        .environment(ToastService())
}
#endif
