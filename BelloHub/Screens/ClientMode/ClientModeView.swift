//
//  ClientModeView.swift
//  BelloHub
//

import SwiftUI

/// Client mode (P4, D240), full screen over everything: what she chose, for one client, and nothing else of the app
/// (no tabs, no way back to the record). Reads the Services it files through and hands them to the screen.
struct ClientModeView: View {
    let request: ClientModeRequest
    /// Called once she handed back with Face ID; true when something was filed.
    let onEnd: (Bool) -> Void
    @Environment(VaultService.self) private var vault
    @Environment(AppLockService.self) private var lock: AppLockService?
    @Environment(FormsService.self) private var forms: FormsService?
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(\.locale) private var locale

    var body: some View {
        ClientModeContentView(viewModel: ClientModeViewModel(
            request: request,
            saver: ClientModeSaver(vault: vault, forms: forms, responses: responses),
            confirmOwner: { [lock] in await lock?.confirmOwner() ?? true },
            locale: locale,
            idleLimit: Self.idleLimit
        ), onEnd: onEnd)
    }

    /// Two minutes; a UI test shortens it with `-uiClientModeIdle <seconds>` (DEBUG) to see the lock.
    private static var idleLimit: TimeInterval {
        #if DEBUG
        if let seconds = LaunchOptions.current.uiClientModeIdle { return seconds }
        #endif
        return ClientModeRules.idleLimit
    }
}
