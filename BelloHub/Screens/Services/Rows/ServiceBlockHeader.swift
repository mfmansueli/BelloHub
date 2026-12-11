//
//  ServiceBlockHeader.swift
//  BelloHub
//

import SwiftUI

/// The title of a block of the Services list (canvas L10, L13): the category, how many services it has and, for her
/// own categories, a "···" native menu (New service here, Rename, Move up, Move down, Delete category) that replaced
/// the Categories screen (D262). The same actions are named actions of the title, a heading, so VoiceOver reaches them
/// from the actions rotor; Switch Control reaches the "···" as a plain button. At the accessibility sizes the count and
/// the menu go under the title (`SectionHeader`). The block of no category and the packages have no menu.
///
/// Identifiers: the title `services.block.<block id>`, the menu `services.blockMenu.<block id>` and its items
/// `services.blockMenu.newService`, `.rename`, `.moveUp`, `.moveDown`, `.delete`.
struct ServiceBlockHeader: View {
    /// What the "···" menu does with the block's category.
    struct Actions {
        let canMoveUp: Bool
        let canMoveDown: Bool
        let newService: () -> Void
        let rename: () -> Void
        let moveUp: () -> Void
        let moveDown: () -> Void
        let delete: () -> Void
    }

    let title: String
    let count: Int
    let blockID: String
    /// Nil for the blocks that are not one of her categories.
    let actions: Actions?

    @Environment(\.locale) private var locale

    var body: some View {
        SectionHeader(
            title: Text(verbatim: title), trailing: .control(AnyView(end)), placement: .inline,
            identifier: "services.block.\(blockID)", titleActions: titleActions
        )
    }

    // MARK: - Parts

    private var end: some View {
        HStack(spacing: Spacing.xs) {
            Text(count, format: .number)
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                .accessibilityLabel(Text(verbatim: SpokenLabel.clean(LocalizedStringResource(
                    "serviceCategories.count", defaultValue: "\(count) services"
                ).resolved(in: locale))))
            if let actions { menu(actions) }
        }
    }

    private func menu(_ actions: Actions) -> some View {
        Menu {
            Button(action: actions.newService) {
                Label { Text("services.blockMenu.newService") } icon: { Image(icon: .plus) }
            }
            .accessibilityIdentifier("services.blockMenu.newService")
            Button(action: actions.rename) {
                Label { Text("services.category.rename.action") } icon: { Image(icon: .pencil) }
            }
            .accessibilityIdentifier("services.blockMenu.rename")
            Section {
                Button(action: actions.moveUp) { Text(ReorderStep.up.title.resolved(in: locale)) }
                    .disabled(!actions.canMoveUp)
                    .accessibilityIdentifier("services.blockMenu.moveUp")
                Button(action: actions.moveDown) { Text(ReorderStep.down.title.resolved(in: locale)) }
                    .disabled(!actions.canMoveDown)
                    .accessibilityIdentifier("services.blockMenu.moveDown")
            }
            Button(role: .destructive, action: actions.delete) {
                Label { Text("services.category.delete.confirm") } icon: { Image(icon: .trash) }
            }
            .accessibilityIdentifier("services.blockMenu.delete")
        } label: {
            Image(icon: .ellipsis)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.roseText)
                .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Text(verbatim: SpokenLabel.clean(LocalizedStringResource(
            "services.blockMenu.label", defaultValue: "Actions for \(title)"
        ).resolved(in: locale))))
        .accessibilityIdentifier("services.blockMenu.\(blockID)")
    }

    /// The menu's actions on the title (L13); a step that cannot move is left out, as `ReorderActions` does.
    private var titleActions: [SectionHeader.TitleAction] {
        guard let actions else { return [] }
        var all = [
            SectionHeader.TitleAction(
                id: "new", title: Text("services.blockMenu.newService"), perform: actions.newService
            ),
            SectionHeader.TitleAction(
                id: "rename", title: Text("services.category.rename.action"), perform: actions.rename
            )
        ]
        if actions.canMoveUp {
            all.append(.init(id: "up", title: Text(ReorderStep.up.title.resolved(in: locale)), perform: actions.moveUp))
        }
        if actions.canMoveDown {
            all.append(.init(
                id: "down", title: Text(ReorderStep.down.title.resolved(in: locale)), perform: actions.moveDown
            ))
        }
        all.append(.init(id: "delete", title: Text("services.category.delete.confirm"), perform: actions.delete))
        return all
    }
}
