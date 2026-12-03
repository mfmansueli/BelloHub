//
//  FieldOptionsSection.swift
//  BelloHub
//

import SwiftUI

/// "Options" in the field editor (8E, D130): one list row per option, its words edited in place, as the answers of a
/// form question; a swipe deletes one, and so does its action for VoiceOver. "Add option" follows, centered. What she
/// writes here is what the visit form and the client's record offer, and it is listed in "Saved options". The rows are
/// her draft until she saves; blanks are dropped then.
struct FieldOptionsSection: View {
    @Binding var answers: [String]
    /// Shown under the list, once something is wrong.
    let error: LocalizedStringKey?
    /// Off where the screen's own title already says "Options".
    var showsTitle = true

    @FocusState private var focused: Int?
    @Environment(\.locale) private var locale

    var body: some View {
        Section {
            ForEach(answers.indices, id: \.self) { index in row(index) }
        } header: {
            if showsTitle {
                Text("recordField.options.title").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
            }
        } footer: {
            problem.listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: 0, trailing: 0))
        }
        Section {
            Button(action: add) {
                Label { Text("recordField.options.add") } icon: { Image(icon: .plus) }
            }
                .buttonStyle(.belloTertiary)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                .accessibilityIdentifier("fieldEditor.answers.addButton")
        }
    }

    // MARK: - Parts

    private func row(_ index: Int) -> some View {
        let number = index + 1
        let name = Text(spoken: LocalizedStringResource(
            "recordField.options.prompt", defaultValue: "Option \(number)"
        ), locale: locale)
        return InlineTextField(
            text: binding(index), label: name, prompt: name, style: .plain, font: Typography.bodyStrong,
            identifier: "fieldEditor.answer.\(index)", onSubmit: add
        )
        .focused($focused, equals: index)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        // A long press on a text field places the cursor: no menu. The named action is the swipe's twin.
        .accessibilityAction(named: deleteTitle(number)) { remove(index) }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) { remove(index) } label: {
                Label { deleteTitle(number) } icon: { Image(icon: .trash) }
            }
            .tint(SwipePalette.destructive)
            .accessibilityIdentifier("fieldEditor.answer.\(index).delete")
        }
    }

    private func deleteTitle(_ number: Int) -> Text {
        Text(spoken: LocalizedStringResource(
            "recordField.options.delete", defaultValue: "Delete option \(number)"
        ), locale: locale)
    }

    @ViewBuilder
    private var problem: some View {
        if let error {
            Text(error)
                .font(Typography.footnote)
                .foregroundStyle(Palette.coralText)
                .accessibilityIdentifier("fieldEditor.answers.error")
        }
    }

    // MARK: - Actions

    private func binding(_ index: Int) -> Binding<String> {
        Binding(
            get: { answers.indices.contains(index) ? answers[index] : "" },
            set: { if answers.indices.contains(index) { answers[index] = $0 } }
        )
    }

    private func add() {
        if let blank = answers.firstIndex(where: { $0.trimmingCharacters(in: .whitespaces).isEmpty }) {
            focused = blank
            return
        }
        answers.append("")
        focused = answers.count - 1
    }

    private func remove(_ index: Int) {
        guard answers.indices.contains(index) else { return }
        focused = nil
        answers.remove(at: index)
    }
}
