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
    /// What the cover reported as it closed, handed to `onEnd` once it is gone: a sheet under it that closes too
    /// must wait for the cover, or the two dismissals collide and the sheet stays.
    @State private var ended: Bool?

    func body(content: Content) -> some View {
        content
            .belloFullScreenCover(item: $request, onDismiss: finish) { request in
                ClientModeView(request: request) { saved in
                    if saved {
                        toasts?.showOnReturn(String(interface: LocalizedStringResource(
                            "clientMode.toast.kept",
                            defaultValue: "Kept in \(BidiIsolate.wrap(request.clientName))'s record"
                        )))
                    }
                    ended = saved
                }
                .toastHost(inPresentation: true)
            }
    }

    private func finish() {
        guard let saved = ended else { return }
        ended = nil
        onEnd(saved)
    }
}

extension View {
    /// Client mode for `request` (`ClientModePresenter`).
    func clientMode(_ request: Binding<ClientModeRequest?>, onEnd: @escaping (Bool) -> Void = { _ in }) -> some View {
        modifier(ClientModePresenter(request: request, onEnd: onEnd))
    }
}
