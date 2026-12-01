//
//  View+FieldPrompt.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Draws a text field's prompt beside the field, in `ink2`, wrapping onto as many lines as it needs. The system
    /// prompt keeps to the field's lines and ended in "…" at the accessibility sizes ("Ex.: Conversar no pr…", owner
    /// 2026-11-30), so the shared fields pass the system a clear copy (VoiceOver still reads it) and show this one
    /// (D139i). Apply it to the `TextField` before its font and padding, so both share them.
    func wrappingPrompt(_ prompt: Text?, isShown: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            if isShown, let prompt {
                prompt
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            self
        }
    }
}

extension Text {
    /// The copy of a prompt the system field gets: read by VoiceOver, never drawn (`wrappingPrompt` draws it). With no
    /// prompt an empty one: given none, the system shows the field's label as its placeholder, and the visit form's
    /// "Remember next time" repeated its own label inside the field (owner 2026-11-30, D139j).
    static func spokenPrompt(_ key: LocalizedStringKey?) -> Text {
        guard let key else { return Text(verbatim: "") }
        return Text(key).foregroundStyle(Color.clear)
    }
}
