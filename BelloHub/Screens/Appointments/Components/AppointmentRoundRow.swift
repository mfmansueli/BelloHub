//
//  AppointmentRoundRow.swift
//  BelloHub
//

import SwiftUI

/// The round actions of a booking (`AppointmentRoundActions`, D166). After "Mark as completed" with no record yet, it
/// asks "Register the visit now?" from here: the row stays in place and Register is now its orange step.
struct AppointmentRoundRow: View {
    let actions: AppointmentRoundActions
    let isWorking: Bool
    @Binding var offersToRegister: Bool
    let onRegisterNow: () -> Void
    let onAction: (AppointmentAction) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        RoundActionRow(actions: actions.round.map(round))
            .registerNowQuestion(isPresented: $offersToRegister, onRegisterNow: onRegisterNow)
    }

    private func round(_ action: AppointmentAction) -> RoundAction {
        let title = action.roundTitle
        return RoundAction(
            id: "appointment.\(action.rawValue)Button", icon: action.icon, title: Text(title.localized(in: locale)),
            words: title.resolved(in: locale), isMain: action == actions.main,
            // The word under the circle is short; the hint says the whole thing.
            hint: Text(action.title), isDisabled: isWorking
        ) { onAction(action) }
    }
}

#if DEBUG
#Preview {
    AppointmentRoundRow(
        actions: AppointmentRoundActions(AppointmentActionLayout(
            primary: .registerVisit, quick: [.complete, .message], secondary: [.runningLate, .reschedule, .cancel]
        )),
        isWorking: false, offersToRegister: .constant(false), onRegisterNow: {}, onAction: { _ in }
    )
    .padding()
    .background(MistBackdrop())
}
#endif
