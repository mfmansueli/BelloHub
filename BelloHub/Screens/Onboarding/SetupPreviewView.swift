//
//  SetupPreviewView.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// DEBUG only, never in Release: the whole setup on an iPhone that is already set up, from the first step with empty
/// fields, so the owner can review the flow on his own phone. There, signing out and in skips the setup
/// (`DefaultsKey.setupCompletedUserID`) and deleting the app would erase the vault. Everything here is throwaway: an
/// in-memory vault, no progress store (nothing in UserDefaults), no booking setup, no server checks or toasts, so the
/// last step's button only closes it. Language and appearance are the app's, inherited from the screen it covers.
struct SetupPreviewView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var profile = ProfileService(vault: VaultService(repository: InMemoryClientRecordRepository()))
    @State private var regions = (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: [])

    var body: some View {
        SetupView(profile: profile, regions: regions, onFinished: { dismiss() }, onExit: { dismiss() })
            .environment(profile)
            .background(Palette.bg.ignoresSafeArea())
    }
}

#Preview {
    SetupPreviewView()
}
#endif
