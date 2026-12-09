//
//  ClientModePresenter.swift
//  BelloHub
//

import SwiftUI

/// Presents client mode full screen over everything (D240): no tabs, no record, no other sheet reachable while the
/// client holds the iPhone. When she hands back, the screen beneath says "Kept in Ana's record" when something was
/// filed, and `onEnd` lets it read the record again.
struct ClientModePresenter: ViewModifier {
    @Binding var request: ClientModeRequest?
    let onEnd: (Bool) -> Void
    @Environment(ToastService.self) private var toasts: ToastService?

    func body(content: Content) -> some View {
        content
            .belloFullScreenCover(item: $request) { request in
                ClientModeView(request: request) { saved in
                    if saved {
                        toasts?.showOnReturn(String(interface: LocalizedStringResource(
                            "clientMode.toast.kept",
                            defaultValue: "Kept in \(BidiIsolate.wrap(request.clientName))'s record"
                        )))
                    }
                    onEnd(saved)
                }
                .toastHost(inPresentation: true)
            }
    }
}

extension View {
    /// Client mode for `request` (`ClientModePresenter`).
    func clientMode(_ request: Binding<ClientModeRequest?>, onEnd: @escaping (Bool) -> Void = { _ in }) -> some View {
        modifier(ClientModePresenter(request: request, onEnd: onEnd))
    }
}
