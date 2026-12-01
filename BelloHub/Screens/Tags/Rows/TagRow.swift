//
//  TagRow.swift
//  BelloHub
//

import SwiftUI

/// One tag in the list (D130, the settings-list row): its color in a tile, its name, how many clients carry it and a
/// chevron into the tag's sheet. One element for VoiceOver.
struct TagRow: View {
    let tag: Tag
    /// "2 clientes", in her client term; nil while the count is not known yet.
    let countText: String?

    var body: some View {
        ListRowContent(title: Text(verbatim: tag.name), accessories: [.chevron], leadingIsGlyph: true) {
            TagDot(color: TagColor(token: tag.colorToken), size: 16)
                .frame(width: 40, height: 40)
                .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                .accessibilityHidden(true)
        } details: {
            if let countText { Text(verbatim: countText) }
        }
        .padding(.vertical, Spacing.xs)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        TagRow(tag: Tag(id: UUID(), name: "Sensitive skin", colorToken: "rose", position: 0), countText: "2 clients")
        TagRow(tag: Tag(id: UUID(), name: "Bridal", colorToken: "sage", position: 1), countText: nil)
    }
}
