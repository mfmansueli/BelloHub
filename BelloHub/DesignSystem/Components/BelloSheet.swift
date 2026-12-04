//
//  BelloSheet.swift
//  BelloHub
//

import SwiftUI

/// The one way the app presents a sheet or a full-screen cover, so every one is a single surface from edge to edge.
///
/// Why: a sheet's own background is the system's grey, and a screen only paints `Palette.bg` where its views are. When
/// a scroll view's content was narrower than the sheet (the import result with nothing under its title), the scroll
/// view took the content's width and the grey showed as strips down both sides, while the bottom bar still spanned
/// the sheet (owner, 2026-11-29, SHEET-1). `presentationBackground(Palette.bg)` makes the sheet itself the app's
/// background, as the system does with its own, so a narrower view can never leave strips. It was set by hand on about
/// fifty sheets and missing on the others; here it is set once for all of them.
///
/// The system's own screens (the share sheet, Safari, the document scanner) keep the system's background:
/// `systemSheet` / `systemFullScreenCover`. `scripts/check-ui-patterns.sh` (rule 9) fails on a bare `.sheet` or
/// `.fullScreenCover` anywhere else.
extension View {
    /// A sheet on the app's background (`Palette.bg`).
    func belloSheet<Content: View>(
        isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: onDismiss) {
            content().onOwnPage()
        }
    }

    /// A sheet for an item, on the app's background (`Palette.bg`).
    func belloSheet<Item: Identifiable, Content: View>(
        item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content
    ) -> some View {
        sheet(item: item, onDismiss: onDismiss) { content($0).onOwnPage() }
    }

    /// A full-screen cover on the app's background (`Palette.bg`).
    func belloFullScreenCover<Content: View>(
        isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        fullScreenCover(isPresented: isPresented, onDismiss: onDismiss) {
            content().onOwnPage()
        }
    }

    /// A full-screen cover for an item, on the app's background (`Palette.bg`).
    func belloFullScreenCover<Item: Identifiable, Content: View>(
        item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content
    ) -> some View {
        fullScreenCover(item: item, onDismiss: onDismiss) {
            content($0).onOwnPage()
        }
    }

    /// A sheet that holds a system screen (the share sheet), which draws its own background and Liquid Glass.
    func systemSheet<Content: View>(
        isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: onDismiss, content: content)
    }

    /// A full-screen cover that holds a system screen (Safari, the document scanner), which draws its own background.
    func systemFullScreenCover<Content: View>(
        isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        fullScreenCover(isPresented: isPresented, onDismiss: onDismiss, content: content)
    }
}

private extension View {
    /// The app's background, and no mist: what a sheet inherits from the screen under it says nothing about its page.
    func onOwnPage() -> some View {
        environment(\.isOnMist, false).presentationBackground(Palette.bg).belloScrollEdge()
    }
}
