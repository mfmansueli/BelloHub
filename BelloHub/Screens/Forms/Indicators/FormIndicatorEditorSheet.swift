//
//  FormIndicatorEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// One indicator of her form (FORMS-A, D122): its name and its ranges, each starting where the one before ends, the
/// last "or more", each with a name and a text only she sees. The help line says the most the answers can add up to
/// today. Ranges never leave a gap or overlap (CustomFormRules ranges): she moves a start one point at a time.
struct FormIndicatorEditorSheet: View {
    let isNew: Bool
    let maxPoints: Int
    let canDelete: Bool
    let onSave: (FormIndicator) -> Void
    let onDelete: () -> Void

    @State private var indicator: FormIndicator
    @State private var showsIssue = false
    @State private var asksDiscard = false
    @State private var removal: RemovalRequest<FormIndicator>?
    private let original: FormIndicator
    @Environment(\.dismiss) private var dismiss

    init(
        indicator: FormIndicator, isNew: Bool, maxPoints: Int, canDelete: Bool,
        onSave: @escaping (FormIndicator) -> Void, onDelete: @escaping () -> Void
    ) {
        self.isNew = isNew
        self.maxPoints = maxPoints
        self.canDelete = canDelete
        self.onSave = onSave
        self.onDelete = onDelete
        let sorted = FormIndicator(
            id: indicator.id, name: indicator.name, ranges: FormScoring.sortedRanges(indicator.ranges)
        )
        _indicator = State(initialValue: sorted)
        original = sorted
    }

    private var hasChanges: Bool { indicator != original }
    private var title: Text {
        let name = original.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return isNew || name.isEmpty ? Text("formIndicator.title.new") : Text(verbatim: name)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                BelloTextField(
                    title: "formIndicator.field.name", text: $indicator.name, prompt: "formIndicator.field.name.prompt",
                    errorMessage: showsIssue && CustomFormRules.issue(of: indicator) == .noName
                        ? "formIndicator.issue.noName" : nil,
                    identifier: "formIndicator.nameField"
                )
                ranges
                if canDelete { deleteButton }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) {
            SheetHeader(
                titleText: title, closeLabel: "common.close", closeIdentifier: "formIndicator.close",
                closeQuestion: DiscardChangesDialog(
                    isPresented: $asksDiscard, identifier: "formIndicator.discard", onDiscard: { dismiss() }
                ),
                onClose: { if hasChanges { asksDiscard = true } else { dismiss() } }
            )
            .padding(.bottom, Spacing.sm)
            .background(Palette.bg)
        }
        .sheetPrimaryAction(Text("formIndicator.save"), identifier: "formIndicator.save", action: save)
        .background(Palette.bg)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(hasChanges)
        .accessibilityIdentifier("formIndicator.sheet")
    }

    // MARK: - Parts

    private var ranges: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("formIndicator.section.ranges")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
                Text(LocalizedStringResource(
                    "formIndicator.ranges.hint", defaultValue: "The answers add up to \(maxPoints) points at most."
                ))
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Array(indicator.ranges.enumerated()), id: \.element.id) { index, range in
                FormRangeCard(
                    range: binding(for: range.id), index: index, ranges: indicator.ranges,
                    onMove: { delta in
                        indicator.ranges = CustomFormRules.movingStart(
                            ofRangeAt: index, by: delta, in: indicator.ranges
                        )
                    },
                    onDelete: { indicator.ranges = CustomFormRules.removingRange(at: index, from: indicator.ranges) }
                )
            }
            if indicator.ranges.count < CustomFormRules.maxRanges {
                Button {
                    indicator.ranges = CustomFormRules.addingRange(to: indicator.ranges, maxPoints: maxPoints)
                } label: {
                    AddRowLabel(title: "formIndicator.addRange")
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("formIndicator.addRange")
            }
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

    private func binding(for id: UUID) -> Binding<FormRange> {
        Binding {
            indicator.ranges.first { $0.id == id } ?? FormRange(id: id, start: 0)
        } set: { updated in
            guard let index = indicator.ranges.firstIndex(where: { $0.id == id }) else { return }
            indicator.ranges[index] = updated
        }
    }

    // MARK: - Actions

    private func save() {
        guard CustomFormRules.issue(of: indicator) == nil else {
            showsIssue = true
            return
        }
        onSave(indicator)
        dismiss()
    }
}
