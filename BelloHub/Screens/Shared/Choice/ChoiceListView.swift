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
    var addTitle: LocalizedStringResource?
    var onAdd: (() -> Void)?
    var emptyIcon = Icon.sparkle
    var emptyTitle: LocalizedStringKey = "choice.empty.title"
    var emptyMessage: LocalizedStringKey = "choice.empty.message"
    var isLoading = false
    var errorMessage: String?
    var retry: (() -> Void)?
    /// Headed parts of the list (CV-NA2: "Recent", then "Everyone"). Empty keeps one plain section; while she searches
    /// the parts give way to one list of what matches, as `ClientPickerList` does.
    var groups: [ChoiceGroup<ID>] = []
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
        .belloSearch(text: $query, isOn: ChoiceSearch.showsSearch(optionCount: options.count))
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
            if groups.isEmpty || !query.isEmpty {
                Section {
                    if let noneTitle, query.isEmpty {
                        row(RowContent(title: noneTitle), isSelected: singleValue == nil,
                            identifier: "\(idPrefix).none") { choose(nil) }
                    }
                    optionRows(Array(shown.enumerated()))
                }
            } else {
                ForEach(Array(groups.enumerated()), id: \.offset) { _, group in
                    let rows = numbered(in: group)
                    if !rows.isEmpty {
                        Section {
                            optionRows(rows)
                        } header: {
                            SectionHeader(title: Text(group.title.localized(in: locale)), placement: .inline)
                                .listRowInsets(
                                    EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0)
                                )
                        }
                    }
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

    /// The rows of one part, each keeping its place in the whole list for its identifier.
    private func optionRows(_ rows: [(offset: Int, element: ChoiceOption<ID>)]) -> some View {
        ForEach(rows, id: \.element.id) { index, option in
            let identifier = "\(idPrefix).\(option.identifier ?? String(index))"
            row(RowContent(option), isSelected: isSelected(option.id), identifier: identifier) {
                choose(option.id)
            }
                .modifier(ChoiceRowActions(
                    isOn: option.isEditable, identifier: identifier,
                    onEdit: onEdit.map { edit in { edit(option.id) } },
                    onDelete: onDelete.map { delete in { delete(option.id) } }
                ))
                // The caller's Delete question opens from this row (`anchor: .row` keyed by the option's id).
                .confirmationRow(option.id)
        }
    }

    /// The options of `group` with their place in the whole list.
    private func numbered(in group: ChoiceGroup<ID>) -> [(offset: Int, element: ChoiceOption<ID>)] {
        let ids = Set(group.ids)
        return shown.enumerated()
            .filter { ids.contains($0.element.id) }
            .map { (offset: $0.offset, element: $0.element) }
    }

    private var emptyState: some View {
        EmptyState(icon: emptyIcon, title: emptyTitle, message: emptyMessage, actions: emptyActions)
            .accessibilityIdentifier("\(idPrefix).empty")
            .centeredOnScreen()
    }

    private var emptyActions: [EmptyStateAction] {
        guard let addTitle, let onAdd else { return [] }
        return [.primary(Text(addTitle), id: "\(idPrefix).empty.newButton", action: onAdd)]
    }

    /// What one row shows: an option, or the "None" row.
    private struct RowContent {
        let title: String
        var subtitle: String?
        var avatarOwnerID: UUID?
        var emoji: String?

        init(title: String) {
            self.title = title
        }

        init(_ option: ChoiceOption<ID>) {
            title = option.title
            subtitle = option.subtitle
            avatarOwnerID = option.avatarOwnerID
            emoji = option.emoji
        }
    }

    private func row(
        _ content: RowContent, isSelected: Bool, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Group {
                if let owner = content.avatarOwnerID {
                    PersonRow(name: content.title, person: .client(owner), accessories: isSelected ? [.check] : []) {
                        if let subtitle = content.subtitle, !subtitle.isEmpty { Text(spoken: subtitle, locale: locale) }
                    }
                } else {
                    plainRow(content, isSelected: isSelected)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .listRowInsets(content.avatarOwnerID == nil ? nil : PersonRowMetrics.listInsets)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(identifier)
    }

    private func plainRow(_ content: RowContent, isSelected: Bool) -> some View {
        HStack(spacing: Spacing.row) {
            if let emoji = content.emoji {
                Text(verbatim: emoji).font(Typography.body).accessibilityHidden(true)
            }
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
/// Delete is `SwipeDeleteButton` (a question follows, so the swipe has no destructive role).
private struct ChoiceRowActions: ViewModifier {
    let isOn: Bool
    let identifier: String
    let onEdit: (() -> Void)?
    let onDelete: (() -> Void)?

    func body(content: Content) -> some View {
        if isOn && (onEdit != nil || onDelete != nil) {
            content
                .swipeActions(edge: .trailing, allowsFullSwipe: false) { actions(place: .swipe) }
                .contextMenu { actions(place: .menu) }
        } else {
            content
        }
    }

    @ViewBuilder
    private func actions(place: SwipeDeleteButton.Place) -> some View {
        if let onDelete {
            SwipeDeleteButton(
                title: Text("choice.action.delete"), icon: .trash, place: place,
                identifier: "\(identifier).deleteAction", action: onDelete
            )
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
