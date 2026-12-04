//
//  RegisterNowQuestion.swift
//  BelloHub
//

import SwiftUI

/// "Register the visit now?", asked from what she tapped to complete it: the round actions, or the bar once they are
/// off the screen.
private struct RegisterNowQuestion: ViewModifier {
    @Binding var isPresented: Bool
    let onRegisterNow: () -> Void

    func body(content: Content) -> some View {
        content.anchoredConfirmation(Text("appointment.register.title"), isPresented: $isPresented) {
            Button(action: onRegisterNow) { Text("appointment.register.now") }
                .accessibilityIdentifier("appointment.registerNowButton")
            Button(role: .cancel) {} label: { Text("appointment.register.later") }
                .accessibilityIdentifier("appointment.registerLaterButton")
        } message: {
            Text("appointment.register.message")
        }
    }
}

extension View {
    func registerNowQuestion(isPresented: Binding<Bool>, onRegisterNow: @escaping () -> Void) -> some View {
        modifier(RegisterNowQuestion(isPresented: isPresented, onRegisterNow: onRegisterNow))
    }
}
