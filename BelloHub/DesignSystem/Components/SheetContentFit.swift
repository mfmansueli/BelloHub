//
//  SheetContentFit.swift
//  BelloHub
//

import SwiftUI

/// A small sheet's height: it opens at the height its content needs and can still be pulled to full height (VISIT-2
/// item 38, D140e). A fixed `.medium` detent cut the content at the largest text sizes ("New option" at AX3: the
/// field and Add under the fold) and left empty space at the default size. Put it on the sheet's scroll view (a
/// `ScrollView` or a `List`): the height is the scroll content plus its insets, which hold the sheet's header, its
/// navigation bar and its pinned bottom bar. Past the screen it is simply `.large`, and the content scrolls.
struct SheetContentFit: ViewModifier {
    /// False leaves the sheet's detents to the caller (a shared sheet that only some callers fit).
    var isActive = true
    /// The fitted height, once the content was measured.
    @State private var height: CGFloat?
    @State private var detent = PresentationDetent.large

    @ViewBuilder
    func body(content: Content) -> some View {
        if isActive { fitted(content) } else { content }
    }

    private func fitted(_ content: Content) -> some View {
        content
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentSize.height + geometry.contentInsets.top + geometry.contentInsets.bottom
            } action: { _, new in
                fit(to: new.rounded(.up))
            }
            .presentationDetents(detents, selection: $detent)
    }

    private var detents: Set<PresentationDetent> {
        guard let height else { return [.large] }
        return [.height(height), .large]
    }

    /// Follows the content while she has not pulled the sheet up, so a line that appears (an error, a suggestion)
    /// grows the sheet instead of hiding under its bar; once pulled to full height it stays there.
    private func fit(to new: CGFloat) {
        guard new > 0, new != height else { return }
        let followsContent = height == nil || detent != .large
        height = new
        if followsContent { detent = .height(new) }
    }
}

extension View {
    /// On a small sheet's scroll view: the sheet takes the height of its content and grows to `.large`
    /// (`SheetContentFit`).
    func fitsSheetToContent(_ isActive: Bool = true) -> some View {
        modifier(SheetContentFit(isActive: isActive))
    }
}
