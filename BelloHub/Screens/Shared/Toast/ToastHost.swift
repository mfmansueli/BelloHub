//
//  ToastHost.swift
//  BelloHub
//

import SwiftUI

/// Draws the app's toast over the view it is applied to (docs/plans/toasts.md section 1.2): once in `RootView`, under
/// the privacy cover, and on every sheet or cover root that raises a toast while it stays open
/// (`.toastHost(inPresentation: true)`). Each host registers in `ToastService`'s stack; only the topmost one on screen
/// draws the pill and plays its haptic, so a toast is never drawn half under a sheet or twice. Only the pill takes
/// touches; everything around it stays tappable. It sits near the bottom, as drawn (`ToastPlacement`).
struct ToastHost: ViewModifier {
    let inPresentation: Bool

    @Environment(ToastService.self) private var toasts
    @Environment(\.motionPolicy) private var policy
    @Environment(\.locale) private var locale
    @State private var id = UUID()
    @State private var landedCue: ToastService.HapticCue?
    @State private var bottomSafeArea: CGFloat = 0
    /// The floating dock under the toast, if any (`FloatingDockHeight`): the pill floats above it.
    @State private var dockHeight: CGFloat = 0

    private var isTop: Bool {
        toasts.topHost == id
    }

    private var entrance: ToastMotion.Entrance {
        ToastMotion.entrance(policy: policy)
    }

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.bottom } action: { bottomSafeArea = $0 }
            .onPreferenceChange(FloatingDockHeight.self) { dockHeight = $0 }
            .overlay(alignment: .bottom) {
                ZStack {
                    if isTop, let toast = toasts.current {
                        pill(for: toast)
                            .padding(.horizontal, Spacing.gutter)
                            .padding(.bottom, ToastPlacement.padding(
                                safeArea: bottomSafeArea, inPresentation: inPresentation, dock: dockHeight
                            ))
                            .id(toast.id)
                            .transition(ToastMotion.transition(for: entrance))
                    }
                }
                .animation(
                    ToastMotion.animation(for: entrance, leaving: toasts.current == nil), value: toasts.current?.id
                )
            }
            .onAppear { toasts.hostAppeared(id, isPresentation: inPresentation) }
            .onDisappear { toasts.hostDisappeared(id) }
            .task(id: toasts.hapticCue) { await land(toasts.hapticCue) }
            .sensoryFeedback(trigger: landedCue) { _, cue in
                cue.map { ToastFeedback.sensory($0.haptic) }
            }
    }

    private func pill(for toast: Toast) -> some View {
        ToastPill(
            glyph: ToastFeedback.glyph(for: toast.kind),
            message: toast.message,
            actionTitle: toast.action?.title.text(in: locale),
            onAction: toasts.performAction,
            onDismiss: toasts.dismiss,
            onFocusChange: { toasts.accessibilityFocusChanged(isFocused: $0) }
        )
        .animation(ToastMotion.animation(for: entrance, leaving: false), value: toast.kind)
    }

    /// The haptic plays as the glyph lands, and only in the host that draws the pill.
    private func land(_ cue: ToastService.HapticCue?) async {
        guard isTop, let cue else { return }
        let delay = ToastMotion.hapticDelay(policy: policy)
        if delay > 0 { try? await Task.sleep(for: .seconds(delay)) }
        guard !Task.isCancelled else { return }
        landedCue = cue
    }
}

extension View {
    /// Draws the app's toast here. `inPresentation` for a sheet or full-screen cover root: a toast raised with
    /// `showOnReturn` waits for it to close.
    func toastHost(inPresentation: Bool = false) -> some View {
        modifier(ToastHost(inPresentation: inPresentation))
    }
}
