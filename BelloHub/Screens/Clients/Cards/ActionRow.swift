//
//  ActionRow.swift
//  BelloHub
//

import SwiftUI

/// A card-sized row that does one thing: an icon, a title, an optional line under it and, when it opens
/// something, a chevron. The profile's Health and consent, the new-client sheet's "Import many at once" and the edit
/// screen's Archive and Merge all use it, so they look and read the same. One element for VoiceOver.
struct ActionRow: View {
    let icon: Icon
    let area: IconTile.Area
    let title: Text
    var subtitle: Text?
    /// A row that deletes: a coral tile, a state and not an area.
    var isDestructive = false
    var showsChevron = true
    let identifier: String
    let action: () -> Void

    init(
        icon: Icon, area: IconTile.Area, title: LocalizedStringKey, subtitle: Text? = nil,
        isDestructive: Bool = false, showsChevron: Bool = true, identifier: String, action: @escaping () -> Void
    ) {
        self.init(
            icon: icon, area: area, title: Text(title), subtitle: subtitle, isDestructive: isDestructive,
            showsChevron: showsChevron, identifier: identifier, action: action
        )
    }

    /// For a title with an argument ("Archive client"), which a key cannot carry.
    init(
        icon: Icon, area: IconTile.Area, title: Text, subtitle: Text? = nil,
        isDestructive: Bool = false, showsChevron: Bool = true, identifier: String, action: @escaping () -> Void
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.area = area
        self.isDestructive = isDestructive
        self.showsChevron = showsChevron
        self.identifier = identifier
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            // The shared row (ROW-1).
            ListRowContent(title: title, accessories: showsChevron ? [.chevron] : []) {
                IconTile(icon: icon, area: area, isDestructive: isDestructive)
            } details: {
                if let subtitle { subtitle }
            }
            .padding(Spacing.md)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .belloCard(cornerRadius: Radius.tileSmall)
        .accessibilityIdentifier(identifier)
    }
}

#Preview {
    ActionRow(
        icon: .download, area: .clients, title: "clients.import",
        subtitle: Text(verbatim: "From contacts or a spreadsheet"),
        identifier: "preview.row", action: {}
    )
    .padding()
}
