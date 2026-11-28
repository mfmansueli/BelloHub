//
//  View+ButtonLoading.swift
//  BelloHub
//

import SwiftUI

extension EnvironmentValues {
    /// Read by `BelloButtonStyle`: a button whose action is running shows a spinner in place of its words.
    @Entry var belloButtonLoading = false
}

extension View {
    /// Shows a spinner inside a `BelloButtonStyle` button while its action runs. The button keeps its size and color
    /// (no jump, no greyed-out look) and ignores further taps; VoiceOver still reads its label.
    func buttonLoading(_ isLoading: Bool) -> some View {
        environment(\.belloButtonLoading, isLoading)
    }
}
