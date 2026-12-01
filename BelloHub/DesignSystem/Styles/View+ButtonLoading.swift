//
//  View+ButtonLoading.swift
//  BelloHub
//

import SwiftUI

extension EnvironmentValues {
    /// Read by `BelloButtonStyle` and `ListRowContent`: a button whose action is running shows a spinner in place of
    /// its words (a row: of its end icons).
    @Entry var belloButtonLoading = false
}

extension View {
    /// The one busy state of the app, for any action that can take more than a moment: a spinner inside a
    /// `BelloButtonStyle` button (in place of its words) or a shared row (`ListRowContent`: `SettingsRow`, `ActionRow`,
    /// in
    /// place of its chevron) while its action runs. The button keeps its size and color (no jump, no greyed-out look)
    /// and ignores further taps, so she cannot start it twice; VoiceOver still reads its label. Put it on the button
    /// itself, not on a container: the taps of everything inside stop.
    func buttonLoading(_ isLoading: Bool) -> some View {
        environment(\.belloButtonLoading, isLoading)
            .allowsHitTesting(!isLoading)
    }
}
