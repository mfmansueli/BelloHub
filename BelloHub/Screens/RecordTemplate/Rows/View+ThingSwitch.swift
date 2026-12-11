//
//  View+ThingSwitch.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// "Switch off" or "Switch on" on a row of one of the app's own things of the visit (D336): the same swipe and long
    /// press as her fields.
    func thingSwitch(_ thing: BuiltInThing, isOn: Bool, perform: @escaping () -> Void) -> some View {
        let button = Button(action: perform) {
            Label {
                Text(isOn ? "recordTemplate.switchOff" : "recordTemplate.switchOn")
            } icon: {
                Image(icon: .power)
            }
        }
        .tint(SwipePalette.neutral)
        .accessibilityIdentifier("recordTemplate.switchAction.\(thing.rawValue)")
        return swipeActions(edge: .leading) { button }.contextMenu { button }
    }
}
