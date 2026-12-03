//
//  VisitDetailActions.swift
//  BelloHub
//

import SwiftUI

/// The round actions of a saved visit (D163, V1): Compare and Post while it has a before and an after, Care, and the
/// return in orange, the next step of a visit that is done.
struct VisitDetailActions: View {
    var onCompare: (() -> Void)?
    var onPost: (() -> Void)?
    let onCare: () -> Void
    let onReturn: () -> Void

    var body: some View {
        RoundActionRow(actions: actions)
    }

    private var actions: [RoundAction] {
        var actions: [RoundAction] = []
        if let onCompare {
            actions.append(RoundAction(
                id: "visitDetail.comparePhotos", icon: .compare, title: Text("visitDetail.action.compare"),
                hint: Text("visitDetail.photos.compare"), perform: onCompare
            ))
        }
        if let onPost {
            actions.append(RoundAction(
                id: "visitDetail.createPost", icon: .photoStack, title: Text("visitDetail.action.post"),
                hint: Text("visitForm.next.createPost"), perform: onPost
            ))
        }
        actions.append(RoundAction(
            id: "visitDetail.careButton", icon: .chat, title: Text("visitDetail.action.care"),
            hint: Text("treatmentFlow.saved.aftercare.send"), perform: onCare
        ))
        actions.append(RoundAction(
            id: "visitDetail.returnButton", icon: .calendar, title: Text("visitDetail.action.return"), isMain: true,
            hint: Text("visitForm.saved.book"), perform: onReturn
        ))
        return actions
    }
}

#if DEBUG
#Preview {
    VisitDetailActions(onCompare: {}, onPost: {}, onCare: {}, onReturn: {})
        .padding()
        .background(MistBackdrop())
}
#endif
