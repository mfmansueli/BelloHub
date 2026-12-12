//
//  DevicesWiring.swift
//  BelloHub
//

import SwiftUI

/// The root's part of devices and keys (multi-device step 6), kept out of `RootView`: the two services in the
/// environment, their session, her device's request sheet (K7), the one recovery-key offer after the setup (K11, D344),
/// and the local drop when this iPhone was removed (D345, checklist 1) with the notice Welcome shows once (K21).
struct DevicesWiring: ViewModifier {
    let dependencies: AppDependencies
    let model: RootViewModel

    @Environment(\.scenePhase) private var scenePhase
    @State private var notice: RemovedHereNotice?
    @State private var offersKey = false

    private var devices: DeviceApprovalService { dependencies.devices }
    private var recoveryKey: RecoveryKeyManager { dependencies.recoveryKey }
    private var userID: String? { dependencies.session.user?.id }

    func body(content: Content) -> some View {
        content
            .task(id: userID) {
                devices.onRemovedHere = { [model, defaults = dependencies.defaults] refused in
                    model.dropAfterRemoval(refused: refused, defaults: defaults)
                }
                notice = dependencies.defaults.string(forKey: DefaultsKey.removedHereNotice)
                    .flatMap(RemovedHereNotice.init(rawValue:))
                if let userID {
                    devices.startListening(userId: userID)
                    recoveryKey.startListening(userId: userID)
                } else {
                    devices.stopListening()
                    recoveryKey.stopListening()
                }
            }
            // Keyed on both, so it runs once the session's user and the open app are both known, whichever came first.
            .task(id: AppOpen(userID: userID, isApp: model.stage == .app)) {
                guard let userID, model.stage == .app else { return }
                devices.startListening(userId: userID)
                await devices.registerSeedFingerprint()
                await devices.refreshIncoming()
                await devices.loadDevices()
            }
            .onChange(of: model.stage) { old, stage in
                if stage == .app, old == .setup, offersAfterSetup, recoveryKey.shouldOffer { offersKey = true }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active, model.stage == .app { Task { await devices.refreshIncoming() } }
            }
            .belloSheet(item: incoming) { _ in DeviceApprovalSheet() }
            .belloSheet(item: $notice, onDismiss: forgetNotice) { RemovedHereSheet(notice: $0) }
            .belloSheet(isPresented: $offersKey) {
                RecoveryKeyOfferSheet(businessName: dependencies.profile.profile?.businessName ?? "")
            }
            .environment(devices)
            .environment(recoveryKey)
    }

    /// K7 shows over the app only, never over Locked or the setup.
    private var incoming: Binding<KeyRequest?> {
        Binding(
            get: { model.stage == .app ? devices.incoming : nil },
            set: { if $0 == nil { devices.closeIncoming() } }
        )
    }

    /// UI tests walk the setup for other flows, so there the offer shows only when a test asks for it.
    private var offersAfterSetup: Bool {
        #if DEBUG
        let options = LaunchOptions.current
        return !options.isUITesting || options.devices.recoveryKey != nil
        #else
        return true
        #endif
    }

    private struct AppOpen: Equatable {
        let userID: String?
        let isApp: Bool
    }

    private func forgetNotice() {
        dependencies.defaults.removeObject(forKey: DefaultsKey.removedHereNotice)
    }
}

extension View {
    func devicesWiring(dependencies: AppDependencies, model: RootViewModel) -> some View {
        modifier(DevicesWiring(dependencies: dependencies, model: model))
    }
}
