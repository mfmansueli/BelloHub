//
//  AppointmentPrimaryBar.swift
//  BelloHub
//

import SwiftUI

/// The visit's main action, pinned to the bottom of the appointment screen so the next step is always in sight (D127):
/// Register visit (or Continue) from an hour before and while it runs, Mark as completed once it is over, the record
/// after. After Mark as completed with no record yet, it asks "Register the visit now?" from this button: the button
/// stays in place and now reads Register visit, the step the question offers.
struct AppointmentPrimaryBar: View {
    let action: AppointmentAction
    let isWorking: Bool
    @Binding var offersToRegister: Bool
    let onRegisterNow: () -> Void
    let onAction: (AppointmentAction) -> Void

    var body: some View {
        Button { onAction(action) } label: {
            Label { Text(action.title) } icon: { Image(icon: action.icon) }
        }
        .buttonStyle(.belloPrimary)
        .buttonLoading(isWorking && action == .complete)
        .disabled(isWorking)
        .accessibilityIdentifier("appointment.\(action.rawValue)Button")
        .anchoredConfirmation(Text("appointment.register.title"), isPresented: $offersToRegister) {
            Button(action: onRegisterNow) { Text("appointment.register.now") }
                .accessibilityIdentifier("appointment.registerNowButton")
            Button(role: .cancel) {} label: { Text("appointment.register.later") }
                .accessibilityIdentifier("appointment.registerLaterButton")
        } message: {
            Text("appointment.register.message")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.top, Spacing.sm)
        .padding(.bottom, Spacing.md)
        .frame(maxWidth: .infinity)
        .background(Palette.bg)
    }
}
