//
//  ChangeConfirmSheet.swift
//  BelloHub
//

import SwiftUI

/// The sheet that confirms a change to something she already has (D126): ✕ and the title at the top, one intro line,
/// the flow's own content (a field to type in, chips to pick the field), the before → after block with "Nothing
/// changes until you confirm", the Reason field when the change needs one, and one primary button at the bottom.
/// One scaffold for updating a field from a client's answer, a correction after 24 h and renaming a saved answer in
/// use, so the three look and read alike.
///
/// Closing asks first while something typed would be lost (`discardChangesDialog`), and a swipe cannot drop it.
///
/// Identifiers: `changeConfirm.close`, `changeConfirm.discard`, `changeConfirm.reason`, the primary's own
/// (`confirmIdentifier`), and the block's `beforeAfter`.
struct ChangeConfirmSheet<Content: View>: View {
    let title: LocalizedStringKey
    /// The one line under the title, only when the title cannot say it alone.
    var intro: Text?
    /// The field's name over the block; nil when the content already names it.
    var label: String?
    let before: String?
    /// The new value as it stands now; the block hides while it is the same as `before`, or empty when it cannot be.
    let after: String
    /// Why it changed, which a correction of a locked record needs (its prompt never says "optional", VISIT-2 item 10);
    /// nil hides the field.
    var reason: Binding<String>?
    /// Quick reasons under the reason field (a correction: "I typed it wrong", ...); a tap fills the field.
    var reasonChoices: [String] = []
    let confirmTitle: Text
    let confirmIdentifier: String
    var isSaving = false
    /// False while the change cannot be saved yet (nothing typed, a reason missing).
    var canConfirm = true
    /// What is missing while the button is off, under it; nil where the block says it by not showing.
    var note: SheetPrimaryBar.Note?
    /// An emptied field is a change too (a correction may clear one); a rename to nothing is not.
    var allowsEmpty = false
    /// A short change (a rename): the sheet takes the height of its content (`fitsSheetToContent`) instead of the
    /// caller's detents.
    var fitsContent = false
    let onConfirm: () -> Void
    let onClose: () -> Void
    @ViewBuilder var content: Content
    @State private var asksDiscard = false

    private var changes: Bool {
        let new = after.trimmingCharacters(in: .whitespacesAndNewlines)
        let old = before?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return (allowsEmpty || !new.isEmpty) && new != old
    }

    /// What she typed and has not saved: the new value or the reason.
    private var hasTyped: Bool {
        changes || !(reason?.wrappedValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                if let intro { ScreenIntro(intro) }
                content
                if changes { preview }
                if let reason {
                    BelloTextField(
                        title: "changeConfirm.reason", text: reason, prompt: "changeConfirm.reason.why",
                        isSensitive: true, identifier: "changeConfirm.reason"
                    )
                    if !reasonChoices.isEmpty { reasonChips(reason) }
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .pinnedHeader {
            SheetHeader(
                title: title, closeLabel: "common.close", closeIdentifier: "changeConfirm.close",
                closeQuestion: DiscardChangesDialog(
                    isPresented: $asksDiscard, identifier: "changeConfirm.discard", onDiscard: onClose
                ),
                onClose: { if hasTyped { asksDiscard = true } else { onClose() } }
            )
        }
        .sheetPrimaryAction(
            confirmTitle, identifier: confirmIdentifier, isLoading: isSaving, isEnabled: canConfirm && changes,
            note: note, action: onConfirm
        )
        .fitsSheetToContent(fitsContent)
        .background(Palette.bg)
        .interactiveDismissDisabled(isSaving || hasTyped)
    }

    /// The field above names them, so the chips carry no title of their own.
    private func reasonChips(_ reason: Binding<String>) -> some View {
        OptionChipsPicker(
            title: Text("changeConfirm.reason"), options: reasonChoices,
            isSelected: { $0 == reason.wrappedValue },
            identifier: { "changeConfirm.reason.\(reasonChoices.firstIndex(of: $0) ?? 0)" },
            onTap: { reason.wrappedValue = $0 }, showsTitle: false
        )
    }

    private var preview: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("beforeAfter.title")
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            BeforeAfterView(label: label, before: before, after: after)
            Text("changeConfirm.footer")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .motionSettle(changes)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var text = "Mandelic acid, Niacinamide, Vitamin C"
    @Previewable @State var reason = ""
    ChangeConfirmSheet(
        title: "personalization.rename",
        intro: Text(verbatim: "After 24 hours the record stays; the fix sits beside it."),
        label: "Products and actives", before: "Mandelic acid, Niacinamide", after: text, reason: $reason,
        confirmTitle: Text("personalization.rename.save"), confirmIdentifier: "preview.save",
        onConfirm: {}, onClose: {},
        content: { BelloTextField(titleText: Text(verbatim: "Corrected"), text: $text) }
    )
}
#endif
