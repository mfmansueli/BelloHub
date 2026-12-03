//
//  PrivacyCover.swift
//  BelloHub
//

import SwiftUI

/// What the app switcher shows instead of her clients: the brand on the page color. Put over everything whenever
/// the scene is not active (docs/06-PRIVACY-SECURITY.md section 5).
struct PrivacyCover: View {
    /// False while the app opens from cold: the plain page, so no still icon flashes before the animated one (D165).
    var showsBrand = true

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            if showsBrand { BrandMark(size: 72) }
        }
        .accessibilityHidden(true)
    }
}
