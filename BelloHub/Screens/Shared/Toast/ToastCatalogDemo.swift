//
//  ToastCatalogDemo.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// The Design Catalog's live toasts: the catalog (Design System) cannot reach `ToastService`, so `RootView` hands it
/// this bridge. It raises a real toast through the real service and host, so `-uiToastHold` and the button can be
/// tested without a feature screen (`ToastCatalogUITests`).
enum ToastCatalogDemo {
    @MainActor
    static func show(_ request: CatalogToastsSection.Request, on toasts: ToastService) {
        let kind = kind(for: request.glyph)
        guard kind != .working else {
            toasts.showWorking(request.message)
            return
        }
        let action = request.withAction ? ToastAction(.undo, perform: request.onAction) : nil
        toasts.show(request.message, kind: kind, action: action)
    }

    private static func kind(for glyph: ToastPill.Glyph) -> ToastKind {
        switch glyph {
        case .done: .done
        case .sent: .sent
        case .waiting: .waiting
        case .problem: .problem
        case .working: .working
        }
    }
}
#endif
