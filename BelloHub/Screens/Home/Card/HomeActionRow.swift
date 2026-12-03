//
//  HomeActionRow.swift
//  BelloHub
//

import SwiftUI

/// Home's round actions (D162): Open, Book, Register, Late, always in this order, the next step in orange
/// (`HomePrimaryAction`). Also on screen while the day loads or fails, with Book and Register.
struct HomeActionRow: View {
    let moment: HomeMoment
    /// Who the card is about, for Late's hint.
    var firstName = ""
    let perform: (HomeAction) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        let main = HomePrimaryAction.at(moment)
        RoundActionRow(actions: HomeAction.shown(at: moment).map { action in
            RoundAction(
                id: Self.identifier(action), icon: icon(action), title: title(action), isMain: action == main,
                hint: hint(action)
            ) { perform(action) }
        })
    }

    static func identifier(_ action: HomeAction) -> String {
        switch action {
        case .open: "home.next.open"
        case .book: "home.quick.newAppointment"
        case .register: "home.quick.registerVisit"
        case .late: "home.next.runningLate"
        }
    }

    private func icon(_ action: HomeAction) -> Icon {
        switch action {
        case .open: .forward
        case .book: .calendar
        case .register: .register
        case .late: .clock
        }
    }

    private func title(_ action: HomeAction) -> Text {
        switch action {
        case .open: Text("home.next.open")
        case .book: Text("clientRecord.action.book")
        case .register: Text("clientRecord.action.register")
        case .late: Text("home.action.late")
        }
    }

    /// One word is short for VoiceOver: what the button opens.
    private func hint(_ action: HomeAction) -> Text? {
        switch action {
        case .open: nil
        case .book: Text("home.quick.newAppointment")
        case .register: Text("home.quick.registerVisit")
        case .late:
            Text(spoken: LocalizedStringResource(
                "home.next.runningLate", defaultValue: "Running late? Tell \(firstName)"
            ), locale: locale)
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.lg) {
        HomeActionRow(moment: HomeMoment()) { _ in }
        HomeActionRow(moment: HomeMoment(hasVisit: true, isToday: true, canTellLate: true)) { _ in }
    }
    .padding()
    .background { MistBackdrop() }
}
#endif
