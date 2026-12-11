//
//  ItemStateLine.swift
//  BelloHub
//

import SwiftUI

/// The state of a list item she switched off, said in grey under its words (More canvas R5, D273), extracted from the
/// Services row: her own choice, so a line and not a chip (a row carries one chip at most, for what needs her). The
/// switch itself lives in the item's editor; the row's swipe (`ItemStateSwipeButton`) is the shortcut. Shows nothing
/// while the item is on.
struct ItemStateLine: View {
    let isOn: Bool
    /// The words while off; "Switched off" unless the item names its state otherwise.
    var offText = Text("itemState.off")

    var body: some View {
        if !isOn {
            offText
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading) {
        Text(verbatim: "Glow facial")
        ItemStateLine(isOn: false)
    }
    .padding()
    .background(Palette.surface)
}
#endif
