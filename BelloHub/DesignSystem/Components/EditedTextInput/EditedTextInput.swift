//
//  EditedTextInput.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// A one-line text input whose every change goes through the value's own rules (`edit`), with the caret where they say.
/// Drawn inside a field (`PhoneTextBox`): it has the field's text, no box of its own.
///
/// Why not SwiftUI's `TextField(text:selection:)` (docs/plans/phone/plan.md, decision J). Read in the iOS 27.2 SDK's
/// interface; not run, since the simulator was taken. Of the list in map-ios section 5 it can give end typing, middle
/// insert, replace and cut. These it cannot:
/// - composition: no SwiftUI interface names marked text, so a half-composed text would be formatted;
/// - Backspace and Delete on a separator: the binding gives only the new text, after the separator is gone;
/// - paste and AutoFill: they arrive as any new text, and only a whole pasted number may move its code to the control;
/// - undo and redo: text set from code is not a step, and nothing makes it one, with its caret and its country;
/// - text and selection are two bindings, and an index of the old text is not valid in the formatted one.
struct EditedTextInput<Value: Equatable>: UIViewRepresentable {
    @Binding var value: Value
    @Binding var isFocused: Bool
    let label: String
    /// Read by VoiceOver when empty. The field around draws it (`ink2`, wrapped).
    let prompt: String
    let hint: String
    let identifier: String
    let keyboard: UIKeyboardType
    let contentType: UITextContentType?
    let height: CGFloat
    let text: (Value) -> String
    let edit: (Value, TextInputEdit) -> (value: Value, caret: Int)
    /// The value while a keyboard composes this text.
    let composing: (Value, String) -> Value

    func makeCoordinator() -> EditedTextCoordinator { EditedTextCoordinator() }

    func makeUIView(context: Context) -> EditedTextField {
        let field = EditedTextField()
        field.delegate = context.coordinator
        field.addTarget(
            context.coordinator, action: #selector(EditedTextCoordinator.editingChanged(_:)), for: .editingChanged
        )
        field.keyboardType = keyboard
        field.textContentType = contentType
        // The text is exact: nothing is corrected, completed or spaced by the system.
        field.autocorrectionType = .no
        field.spellCheckingType = .no
        field.smartInsertDeleteType = .no
        field.smartDashesType = .no
        field.smartQuotesType = .no
        field.inlinePredictionType = .no
        // A long number gets smaller before any of it is out of sight.
        field.adjustsFontSizeToFitWidth = true
        field.minimumFontSize = Typography.body.size
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateUIView(_ field: EditedTextField, context: Context) {
        connect(context.coordinator)
        style(field, in: context.environment)
        field.accessibilityLabel = label
        field.accessibilityHint = hint.isEmpty ? nil : hint
        field.accessibilityIdentifier = identifier
        context.coordinator.show(text(value), in: field)
        focus(field, coordinator: context.coordinator)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: EditedTextField, context: Context) -> CGSize? {
        let line = (uiView.font?.lineHeight ?? 0).rounded(.up) + 2 * Spacing.sm
        return CGSize(width: proposal.replacingUnspecifiedDimensions().width, height: max(height, line))
    }

    // MARK: - Private

    private func connect(_ coordinator: EditedTextCoordinator) {
        coordinator.currentText = { text(value) }
        coordinator.keepRaw = { raw in value = composing(value, raw) }
        coordinator.snapshot = {
            let kept = value
            return { value = kept }
        }
        coordinator.focusChanged = { isFocused = $0 }
        coordinator.apply = { change in
            let old = value
            let answer = edit(old, change)
            // Written only when it changed: a form saves or turns dirty on every write.
            if answer.value != old { value = answer.value }
            return EditedTextCoordinator.Answer(
                text: text(answer.value), caret: answer.caret, isChange: answer.value != old
            )
        }
    }

    /// Left to right in every language, at the leading edge of the screen's language.
    private func style(_ field: EditedTextField, in environment: EnvironmentValues) {
        let font = Typography.body.uiFont(
            at: environment.dynamicTypeSize, legibilityWeight: environment.legibilityWeight
        )
        let paragraph = NSMutableParagraphStyle()
        paragraph.baseWritingDirection = .leftToRight
        paragraph.alignment = environment.layoutDirection == .rightToLeft ? .right : .left
        field.semanticContentAttribute = .forceLeftToRight
        if field.font != font || field.textAlignment != paragraph.alignment {
            field.defaultTextAttributes = [
                .font: font, .foregroundColor: UIColor(Palette.ink), .paragraphStyle: paragraph
            ]
            field.textAlignment = paragraph.alignment
        }
        field.tintColor = UIColor(Palette.roseText)
        field.attributedPlaceholder = NSAttributedString(
            string: prompt, attributes: [.foregroundColor: UIColor.clear, .font: font]
        )
    }

    /// Follows a change of `isFocused` only, after this update: a first responder asks for updates of its own.
    private func focus(_ field: EditedTextField, coordinator: EditedTextCoordinator) {
        guard coordinator.givenFocus != isFocused else { return }
        coordinator.givenFocus = isFocused
        let opens = isFocused
        Task { @MainActor in
            _ = opens ? field.becomeFirstResponder() : field.resignFirstResponder()
        }
    }
}
