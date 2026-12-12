//
//  NoKeyView.swift
//  BelloHub
//

import SwiftUI

/// K22 pushed from K4's "I don't have another device". "Look for the key again" goes back to K4, which keeps reading
/// iCloud Keychain and asking her other devices.
struct NoKeyView: View {
    let onSignOut: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            NoKeyContent(onSignOut: onSignOut, onLookAgain: { dismiss() })
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.lg)
        }
        .background(Palette.bg)
        .navigationBarTitleDisplayMode(.inline)
    }
}
