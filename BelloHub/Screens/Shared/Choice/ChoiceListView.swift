//
//  ChoiceListView.swift
//  BelloHub
//

import SwiftUI

/// The screen a `ChoiceLink` pushes (D108, DESIGN.md "Choice pattern"), like the lists Calendar and Settings push
/// from a form row: "New …" first when the caller can create one in place, an optional "None" row, then every option
/// with a check mark on the chosen ones. One choice returns to the form as soon as it is made, a new item made from
/// "New …" included; several stay until Done. The system search appears once the list is long
/// (`ChoiceSearch.threshold`). Loading, error and empty states are `ScreenStateView`'s; the empty state offers the
/// add action, so the list is never a dead end.
///
/// Identifiers: `<idPrefix>.list`, rows `<idPrefix>.<identifier>` when the option has a stable one (a region's
/// code) and `<idPrefix>.<index>` (in the order shown) otherwise, `<idPrefix>.none`,
/// `<idPrefix>.newButton`, `<idPrefix>.doneButton`, `<idPrefix>.empty`, `<idPrefix>.loading`, `<idPrefix>.error`.
struct ChoiceListView<ID: Hashable>: View {
    let title: LocalizedStringResource
    let options: [ChoiceOption<ID>]
    let selection: ChoiceSelection<ID>
    let idPrefix: String
    /// The row that clears a single choice ("No plan"); nil when a choice is required.
    var noneTitle: String?
    /// "New service": the caller opens its editor; what it creates comes back chosen.
    var addTitle: LocalizedStringKey?
    var onAdd: (() -> Void)?
    var emptyIcon = Icon.sparkle
    var emptyTitle: LocalizedStringKey = "choice.empty.title"
    var emptyMessage: LocalizedStringKey = "choice.empty.message"
    var isLoading = false
    var errorMessage: String?
    var retry: (() -> Void)?
    /// Her own rows (`ChoiceOption.isEditable`): Edit opens the item's own editor; Delete asks first with the same
    /// words as the item's management screen and deletes through the same Service call (the caller owns both, one rule
    /// per item). After a deletion the caller drops the item from the choice.
    var onEdit: ((ID) -> Void)?
    var onDelete: ((ID) -> Void)?
    /// What a query matches; by default the title and the line under it (`ChoiceSearch`).
    var matches: (ChoiceOption<ID>, String) -> Bool = { option, query in
        ChoiceSearch.matches([option.title, option.subtitle ?? ""], query: query)
    }

    @State private var query = ""
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    private var phase: ScreenPhase {
        ScreenPhase.resolve(
            isLoading: isLoading && options.isEmpty, errorMessage: errorMessage, isEmpty: options.isEmpty
        )
    }

    /// Each id once: the system list counts its rows by id, and two rows with one id break its updates.
    private var distinct: [ChoiceOption<ID>] {
        var seen = Set<ID>()
        return options.filter { seen.insert($0.id).inserted }
    }

    private var shown: [ChoiceOption<ID>] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return distinct }
        return distinct.filter { matches($0, trimmed) }
    }

    var body: some View {
        ScreenStateView(phase: phase, prefix: idPrefix, retry: retry) {
            emptyState
        } content: {
            list
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Palette.bg)
        .navigationTitle(Text(title.localized(in: locale)))
        .navigationBarTitleDisplayMode(.inline)
        .modifier(ChoiceSearchable(isOn: ChoiceSearch.showsSearch(optionCount: options.count), query: $query))
        .toolbar {
            if case .multiple = selection {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: { Text("common.done") }
                        .accessibilityIdentifier("\(idPrefix).doneButton")
                }
            }
        }
        // A single choice returns as soon as it is made: a tap here, or the item "New …" just created. A choice that
        // goes back to none (the chosen item was deleted here) keeps the list open.
        .onChange(of: singleValue) { _, chosen in if chosen != nil { dismiss() } }
    }

    // MARK: - Parts

    private var list: some View {
        List {
            if let addTitle, let onAdd {
                Section {
                    Button(action: onAdd) { AddRowLabel(title: addTitle) }
                        .listRowBackground(Palette.surface)
                        .accessibilityIdentifier("\(idPrefix).newButton")
                }
            }
            Section {
                if let noneTitle, query.isEmpty {
                    row(RowContent(title: noneTitle), isSelected: singleValue == nil,
                        identifier: "\(idPrefix).none") { choose(nil) }
                }
                ForEach(Array(shown.enumerated()), id: \.element.id) { index, option in
                    let identifier = "\(idPrefix).\(option.identifier ?? String(index))"
                    row(RowContent(title: option.title, subtitle: option.subtitle, avatarOwnerID: option.avatarOwnerID),
                        isSelected: isSelected(option.id), identifier: identifier) { choose(option.id) }
                        .modifier(ChoiceRowActions(
                            isOn: option.isEditable, identifier: identifier,
                            onEdit: onEdit.map { edit in { edit(option.id) } },
                            onDelete: onDelete.map { delete in { delete(option.id) } }
                        ))
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .overlay {
            if shown.isEmpty && !query.isEmpty { ContentUnavailableView.search(text: query) }
        }
        .accessibilityIdentifier("\(idPrefix).list")
    }

    private var emptyState: some View {
        EmptyState(icon: emptyIcon, title: emptyTitle, message: emptyMessage, actionTitle: addTitle, action: onAdd)
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.xl)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("\(idPrefix).empty")
    }

    /// What one row shows: an option, or the "None" row.
    private struct RowContent {
        let title: String
        var subtitle: String?
        var avatarOwnerID: UUID?
    }

    private func row(
        _ content: RowContent, isSelected: Bool, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.row) {
                if let owner = content.avatarOwnerID { PhotoAvatar(name: content.title, ownerID: owner, size: 36) }
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(spoken: content.title, locale: locale)
                        .font(isSelected ? Typography.bodyStrong : Typography.body).foregroundStyle(Palette.ink)
                    if let subtitle = content.subtitle, !subtitle.isEmpty {
                        Text(spoken: subtitle, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if isSelected {
                    Image(icon: .check)
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.roseText)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(Palette.surface)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(identifier)
    }

    // MARK: - Choosing

    private var singleValue: ID? {
        if case .single(let binding) = selection { return binding.wrappedValue }
        return nil
    }

    private func isSelected(_ id: ID) -> Bool {
        switch selection {
        case .single(let binding): binding.wrappedValue == id
        case .multiple(let binding): binding.wrappedValue.contains(id)
        }
    }

    private func choose(_ id: ID?) {
        switch selection {
        case .single(let binding):
            // The same choice again, or "None", returns here; a new one returns through `onChange`.
            let isSame = binding.wrappedValue == id
            binding.wrappedValue = id
            if isSame || id == nil { dismiss() }
        case .multiple(let binding):
            guard let id else {
                binding.wrappedValue = []
                return
            }
            if binding.wrappedValue.contains(id) {
                binding.wrappedValue.remove(id)
            } else {
                binding.wrappedValue.insert(id)
            }
        }
    }
}

/// Edit and Delete on one of her own rows: the trailing swipe (Delete in `SwipePalette.destructive`, never the tab
/// tint) and the same two in the long-press menu, so neither needs a swipe (AX-M). Fixed options get neither.
///
/// The swipe's Delete has no destructive role: with it the system list takes the row out at once, before she answers
/// the confirmation, so a Cancel (or a delete that failed) left a row the list no longer counted, and the next update
/// stopped the app (UICollectionView "invalid number of items", seen 2026-11-28). The red tint says it instead; the
/// long-press menu keeps the role, which only colors the item.
private struct ChoiceRowActions: ViewModifier {
    let isOn: Bool
    let identifier: String
    let onEdit: (() -> Void)?
    let onDelete: (() -> Void)?

    func body(content: Content) -> some View {
        if isOn && (onEdit != nil || onDelete != nil) {
            content
                .swipeActions(edge: .trailing, allowsFullSwipe: false) { actions(deleteRole: nil) }
                .contextMenu { actions(deleteRole: .destructive) }
        } else {
            content
        }
    }

    @ViewBuilder
    private func actions(deleteRole: ButtonRole?) -> some View {
        if let onDelete {
            Button(role: deleteRole, action: onDelete) {
                Label { Text("choice.action.delete") } icon: { Image(icon: .trash) }
            }
            .tint(SwipePalette.destructive)
            .accessibilityIdentifier("\(identifier).deleteAction")
        }
        if let onEdit {
            Button(action: onEdit) {
                Label { Text("choice.action.edit") } icon: { Image(icon: .pencil) }
            }
            .tint(SwipePalette.neutral)
            .accessibilityIdentifier("\(identifier).editAction")
        }
    }
}

/// The system search on a choice list, only once the list is long enough to need it (`ChoiceSearch.threshold`).
private struct ChoiceSearchable: ViewModifier {
    let isOn: Bool
    @Binding var query: String

    func body(content: Content) -> some View {
        if isOn {
            content.searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always))
        } else {
            content
        }
    }
}
