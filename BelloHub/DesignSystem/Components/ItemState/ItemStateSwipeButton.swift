//
//  ItemStateSwipeButton.swift
//  BelloHub
//

import SwiftUI

/// The shortcut that switches a list item off or on (More canvas R5, D273), extracted from the Services row: "Switch
/// off" or "Switch on" in the positive swipe fill. The same button goes in the row's swipe and in its long-press menu;
/// add `itemStateAction` on the row so VoiceOver has it too.
struct ItemStateSwipeButton: View {
    let isOn: Bool
    let identifier: String
    let onSetOn: (Bool) -> Void

    var body: some View {
        Button { onSetOn(!isOn) } label: { ItemStateSwipeButton.title(isOn: isOn) }
            .tint(SwipePalette.positive)
            .accessibilityIdentifier(identifier)
    }

    /// What the shortcut does now: switch off what is on, switch on what is off.
    static func title(isOn: Bool) -> Text {
        Text(isOn ? "itemState.switchOff" : "itemState.switchOn")
    }
}

extension View {
    /// The swipe's Switch off / Switch on for VoiceOver, wherever the row is.
    func itemStateAction(isOn: Bool, onSetOn: @escaping (Bool) -> Void) -> some View {
        accessibilityAction(named: ItemStateSwipeButton.title(isOn: isOn)) { onSetOn(!isOn) }
    }
}
