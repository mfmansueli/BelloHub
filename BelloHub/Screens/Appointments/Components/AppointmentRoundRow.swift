//
//  AppointmentRoundRow.swift
//  BelloHub
//

import SwiftUI

/// The round actions of a booking (`AppointmentRoundActions`, D166): everything close at hand but the main step, which
/// is the pinned button (`AppointmentPrimaryBar`), so none of them is orange.
struct AppointmentRoundRow: View {
    let actions: [AppointmentAction]
    let isWorking: Bool
    let onAction: (AppointmentAction) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        RoundActionRow(actions: actions.map(round))
    }

    private func round(_ action: AppointmentAction) -> RoundAction {
        let title = action.roundTitle
        return RoundAction(
            id: "appointment.\(action.rawValue)Button", icon: action.icon, title: Text(title.localized(in: locale)),
            words: title.resolved(in: locale),
            hint: action.roundHint(in: locale).map { Text(verbatim: $0) }, isDisabled: isWorking
        ) { onAction(action) }
    }
}

#if DEBUG
#Preview {
    AppointmentRoundRow(actions: [.message, .complete, .reschedule], isWorking: false, onAction: { _ in })
        .padding()
        .background(MistBackdrop())
}
#endif
