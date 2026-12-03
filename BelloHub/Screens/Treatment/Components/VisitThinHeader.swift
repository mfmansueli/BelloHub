//
//  VisitThinHeader.swift
//  BelloHub
//

import SwiftUI

/// Who the visit is for once the top has scrolled away (D163): a small face, the name and what to be careful about. The
/// allergy never leaves the screen, at any text size, so it stays here in words and not as a symbol alone.
struct VisitThinHeader: View {
    let name: String
    let ownerID: UUID
    /// The allergies and sensitivities; nil when there are none.
    let alert: String?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let face: CGFloat = 28

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            if !dynamicTypeSize.isAccessibilitySize || alert == nil {
                HStack(spacing: Spacing.sm) {
                    PhotoAvatar(name: name, ownerID: ownerID, size: Self.face)
                        .fixedAvatarText()
                        .accessibilityHidden(true)
                    Text(verbatim: name).font(Typography.metaStrong).foregroundStyle(Palette.ink).lineLimit(1)
                }
            }
            if let alert { VisitAlertLine(text: alert) }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.bg)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.hairline).frame(height: 1) }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("visitForm.thinHeader")
    }
}
