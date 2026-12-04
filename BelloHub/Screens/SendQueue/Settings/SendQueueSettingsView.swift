//
//  SendQueueSettingsView.swift
//  BelloHub
//

import SwiftUI

/// "Messages to send" in More, Messages (D176): whether the iPhone tells her when messages wait, then each kind of
/// message with its switch and its time. Native toggles, time pickers and menus in the app's cards, as Notifications.
struct SendQueueSettingsView: View {
    @Environment(NotificationSettingsService.self) private var service
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        SendQueueSettingsContentView(viewModel: SendQueueSettingsViewModel(service: service, toasts: toasts))
    }
}
