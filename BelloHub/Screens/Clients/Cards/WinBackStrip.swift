//
//  WinBackStrip.swift
//  BelloHub
//

import SwiftUI

/// "Not back in 2+ months: 3 clients", one action line (notice level 2) to the Win back screen (2.8, the follow-up
/// queue on "Not back"), where each of them has a message ready (CLI-07).
struct WinBackStrip: View {
    /// How many, with what she calls the people she serves: "3 clients", "1 patient" (`ClientTerm.countText`).
    let counted: String
    let onOpen: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        ActionLine(
            text: Text(spoken: LocalizedStringResource(
                "clients.winBack.due", defaultValue: "Not back in 2+ months: \(BidiIsolate.wrap(counted))"
            ), locale: locale),
            identifier: "clients.winBack", hint: Text("clients.winBack.hint"), action: onOpen
        )
        .motionNumber(counted)
        .padding(.horizontal, Spacing.gutter)
    }
}

#if DEBUG
#Preview {
    WinBackStrip(counted: "3 clients", onOpen: {})
}
#endif
