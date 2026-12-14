//
//  ActionRow.swift
//  BelloHub
//

import SwiftUI

/// A card-sized row that does one thing: an icon, a title, an optional line under it and, when it opens
/// something, a chevron. The new-client sheet's "Import many at once" stands alone on its own card; the edit screen's
/// Export, Merge, Archive and Delete data are rows of one grouped card (`standsAlone: false` inside a `ListCard`,
/// CV-CL4). One element for VoiceOver.
struct ActionRow: View {
    let icon: Icon
    let area: IconTile.Area
    let title: Text
    var subtitle: Text?
    /// A row that deletes: a coral tile, a state and not an area.
    var isDestructive = false
    var showsChevron = true
    /// On its own card; off for a row of a `ListCard`, which draws the card and the lines between rows.
    var standsAlone = true
    let identifier: String
    let action: () -> Void

    init(
        icon: Icon, area: IconTile.Area, title: LocalizedStringKey, subtitle: Text? = nil,
        isDestructive: Bool = false, showsChevron: Bool = true, standsAlone: Bool = true, identifier: String,
        action: @escaping () -> Void
    ) {
        self.init(
            icon: icon, area: area, title: Text(title), subtitle: subtitle, isDestructive: isDestructive,
            showsChevron: showsChevron, standsAlone: standsAlone, identifier: identifier, action: action
        )
    }

    /// For a title with an argument ("Archive client"), which a key cannot carry.
    init(
        icon: Icon, area: IconTile.Area, title: Text, subtitle: Text? = nil,
        isDestructive: Bool = false, showsChevron: Bool = true, standsAlone: Bool = true, identifier: String,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.area = area
        self.isDestructive = isDestructive
        self.showsChevron = showsChevron
        self.standsAlone = standsAlone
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
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, standsAlone ? Spacing.md : Spacing.row)
            .frame(minHeight: standsAlone ? 64 : Spacing.touchTarget + Spacing.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .modifier(OwnCard(isOn: standsAlone))
        .accessibilityIdentifier(identifier)
    }
}

private struct OwnCard: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        if isOn { content.belloCard(cornerRadius: Radius.tileSmall) } else { content }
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
