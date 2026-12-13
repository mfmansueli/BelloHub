//
//  DevicesUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of track MD (master build plan): devices and keys (multi-device step 6). A stub from the shared
/// foundation (W2), called by `UITestSeeding.seedIfRequested`, so the track fills only this file and never the shared
/// one. DEBUG only.
enum DevicesUITestSeeding {
    /// `-uiDevices newDevice…`: the workspace was seeded with the UI-test key, then this install loses it, as a new
    /// iPhone that signed in before her key arrived; the key comes back through the K4 exchange. Only the UI test's
    /// in-memory store is emptied here, never a Keychain.
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {
        guard options.isUITesting, options.devices.startsWithoutKey,
              dependencies.keyManager.store is InMemoryKeyStore else { return }
        try? dependencies.keyManager.store.deleteSeed()
        dependencies.keyManager.lock()
    }
}
#endif
