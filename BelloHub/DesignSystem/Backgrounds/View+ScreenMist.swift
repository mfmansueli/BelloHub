//
//  View+ScreenMist.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// A whole screen on the brand's drifting mist (D164, D270): the clouds behind it and `isOnMist` for what sits
    /// on it, so its links take the ink measured on the mist. Every screen opened from More and every editor sheet that
    /// stands on the mist says it here, once, instead of pairing `MistBackdrop` and the environment by hand. A client's
    /// pages and sheets take her own colors with `onClientMist(_:)`. Plain (D174) still draws the plain page.
    func screenMist() -> some View {
        environment(\.isOnMist, true)
            .background { MistBackdrop() }
    }
}
