//
//  View+SaveOnLeave.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// A typed field of a settings screen saves when she leaves it (More canvas R3, D271): when it loses the focus and
    /// when the screen goes away with the focus still in it. The rest of a settings screen saves on change, with no
    /// button. `isFocused` is the field's own `@FocusState`.
    func saveOnLeave(focused isFocused: Bool, perform save: @escaping () -> Void) -> some View {
        onChange(of: isFocused) { wasFocused, focused in
            if wasFocused, !focused { save() }
        }
        .onDisappear { if isFocused { save() } }
    }
}
