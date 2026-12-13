//
//  FormIndicatorEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// One indicator of her form (FORMS-A, D122): its name and its ranges, each starting where the one before ends, the
/// last "or more", each with a name and a text only she sees. The help line says the most the answers can add up to
/// today. Ranges never leave a gap or overlap (CustomFormRules ranges): she moves a start one point at a time.
struct FormIndicatorEditorSheet: View {
    let maxPoints: Int
    /// Every total the answers can give; nil when there are too many to list.
    let possiblePoints: Set<Int>?
    let canDelete: Bool
    let onChange: (FormIndicator) -> Void
    let onSave: (FormIndicator) -> Void
    let onDelete: () -> Void
    /// What turning the result by points off and adding another indicator do; nil for a new one.
    let points: Points?

    struct Points {
        let turnOff: () -> Void
        /// Nil when the form has as many as it can.
        let addIndicator: (() -> Void)?
    }

    @State private var indicator: FormIndicator
    @State private var showsIssue = false
    @State private var asksDiscard = false
    @State private var removal: RemovalRequest<FormIndicator>?
    private let original: FormIndicator
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        edit: FormBuilderViewModel.IndicatorEdit, maxPoints: Int, possiblePoints: Set<Int>? = nil, canDelete: Bool,
        onChange: @escaping (FormIndicator) -> Void, onSave: @escaping (FormIndicator) -> Void,
        onDelete: @escaping () -> Void, points: Points? = nil
    ) {
        self.maxPoints = maxPoints
        self.possiblePoints = possiblePoints
        self.canDelete = canDelete
        self.onChange = onChange
        self.onSave = onSave
        self.onDelete = onDelete
        self.points = points
        _indicator = State(initialValue: Self.sorted(edit.indicator))
        original = Self.sorted(edit.original)
    }

    private var hasChanges: Bool { indicator != original }
    private var problem: FormIssue.IndicatorProblem? { CustomFormRules.issue(of: indicator, maxPoints: maxPoints) }
    private var unreachable: Set<UUID> {
        CustomFormRules.unreachableRangeIDs(indicator.ranges, maxPoints: maxPoints)
    }
    private var empty: Set<UUID> {
        CustomFormRules.emptyRangeIDs(indicator.ranges, possiblePoints: possiblePoints)
    }
    /// A range nobody reaches is said at once and stops the save; a missing name only after she tried.
    private var canSave: Bool { problem == nil || problem == .noName }
    private var title: Text {
        let isNew = original.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return Text(isNew ? "formIndicator.title.new" : "formIndicator.title")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    BelloTextField(
                        title: "formIndicator.field.name", text: $indicator.name,
                        prompt: "formIndicator.field.name.prompt",
                        errorMessage: showsIssue && problem == .noName ? "formIndicator.issue.noName" : nil,
                        identifier: "formIndicator.nameField"
                    )
                    ranges
                    if unreachable.isEmpty {
                        StatusLine(
                            text: Text(LocalizedStringResource(
                                "formIndicator.ranges.hint",
                                defaultValue: """
                                The answers add up to \(maxPoints) points at most. You name each range. \
                                Only you see them.
                                """
                            )),
                            icon: .lock
                        )
                        .accessibilityIdentifier("formIndicator.hint")
                    }
                    if let points { pointsActions(points) }
                    if canDelete { deleteButton }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .onClientMist(nil)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(hasChanges)
        // Typing stops at the caps of the name, range names and notes (`CustomFormRules.cappingWords`).
        .onChange(of: indicator) {
            let capped = CustomFormRules.cappingWords(indicator)
            if capped != indicator { indicator = capped }
        }
        .onChange(of: indicator) { _, changed in onChange(changed) }
    }

    // MARK: - Parts

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { if hasChanges { asksDiscard = true } else { dismiss() } }
                .accessibilityIdentifier("formIndicator.close")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "formIndicator.discard", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            ToolbarConfirmButton(title: Text("formBuilder.save"), action: save)
                .disabled(!canSave)
                .accessibilityIdentifier("formIndicator.save")
        }
    }

    private var ranges: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            FieldHeader("formIndicator.section.ranges")
            ForEach(Array(indicator.ranges.enumerated()), id: \.element.id) { index, range in
                FormRangeCard(
                    range: binding(for: range.id), index: index, ranges: indicator.ranges,
                    warning: warning(for: range.id),
                    onMove: { delta in
                        indicator.ranges = CustomFormRules.movingStart(
                            ofRangeAt: CustomFormRules.movableStart(ofRangeAt: index), by: delta, in: indicator.ranges
                        )
                    },
                    onDelete: { indicator.ranges = CustomFormRules.removingRange(at: index, from: indicator.ranges) }
                )
            }
            if indicator.ranges.count < CustomFormRules.maxRanges {
                AddLinkButton(title: "formIndicator.addRange", identifier: "formIndicator.addRange") {
                    indicator.ranges = CustomFormRules.addingRange(to: indicator.ranges, maxPoints: maxPoints)
                }
            }
        }
    }

    /// What the board leaves to the form itself: another indicator, and the result by points off.
    private func pointsActions(_ points: Points) -> some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if let add = points.addIndicator {
                AddLinkButton(title: "formBuilder.addIndicator", identifier: "formBuilder.addIndicator") {
                    guard problem == nil else { return showsIssue = true }
                    onSave(indicator)
                    add()
                }
            }
            ToggleRow(
                title: LocalizedStringResource("formBuilder.points.toggle").resolved(in: locale),
                subtitle: LocalizedStringResource("formBuilder.points.hint").resolved(in: locale),
                isOn: Binding(get: { true }, set: { if !$0 { turnOff(points) } }),
                identifier: "formBuilder.pointsToggle"
            )
            .belloCard()
        }
    }

    private var deleteButton: some View {
        Button { removal = .delete(original) } label: { Text("formIndicator.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("formIndicator.delete")
            .removalDialog(
                $removal, title: { _, _ in Text("formIndicator.delete.confirm") },
                message: { _, _ in Text("formIndicator.delete.message") }, identifier: "formIndicator.deleteConfirm",
                onConfirm: { _, _ in
                    onDelete()
                    dismiss()
                }
            )
    }

    private func warning(for id: UUID) -> LocalizedStringResource? {
        if unreachable.contains(id) { return FormsWording.issue(.unreachableRange, maxPoints: maxPoints) }
        return empty.contains(id) ? FormsWording.caution(.emptyRange) : nil
    }

    private func binding(for id: UUID) -> Binding<FormRange> {
        Binding {
            indicator.ranges.first { $0.id == id } ?? FormRange(id: id, start: 0)
        } set: { updated in
            guard let index = indicator.ranges.firstIndex(where: { $0.id == id }) else { return }
            indicator.ranges[index] = updated
        }
    }

    private static func sorted(_ indicator: FormIndicator) -> FormIndicator {
        FormIndicator(
            id: indicator.id, name: indicator.name, ranges: FormScoring.sortedRanges(indicator.ranges)
        )
    }

    // MARK: - Actions

    private func turnOff(_ points: Points) {
        points.turnOff()
        dismiss()
    }

    private func save() {
        guard problem == nil else {
            showsIssue = true
            return
        }
        onSave(indicator)
        dismiss()
    }
}
