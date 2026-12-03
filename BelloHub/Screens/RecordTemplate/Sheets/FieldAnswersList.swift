//
//  FieldAnswersList.swift
//  BelloHub
//

import SwiftUI

/// "Respostas" in the field editor (D130): one text field per answer with its trash button, and "Adicionar resposta"
/// under them. What she types here is what the visit form and the client's record offer, and it is listed in
/// "Respostas salvas". The rows are her draft until she saves; blanks are dropped then.
struct FieldAnswersList: View {
    @Binding var answers: [String]
    /// Shown under the list instead of the hint, once something is wrong.
    let error: LocalizedStringKey?
    let maximumLength: Int

    @FocusState private var focused: Int?
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("recordField.options.title").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            ForEach(answers.indices, id: \.self) { index in
                row(index)
            }
            Button(action: add) {
                Label { Text("recordField.options.add") } icon: { Image(icon: .plus) }
                    .font(Typography.bodyStrong)
                    .frame(minHeight: Spacing.touchTarget, alignment: .leading)
            }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier("fieldEditor.answers.addButton")
            if let error {
                Text(error).font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("fieldEditor.answers.error")
            } else {
                Text("recordField.options.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    private func row(_ index: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
        let number = index + 1
        return HStack(spacing: Spacing.sm) {
            TextField(text: binding(index), prompt: Text(spoken: LocalizedStringResource(
                "recordField.options.prompt", defaultValue: "Option \(number)"
            ), locale: locale)) {
                Text(spoken: LocalizedStringResource(
                    "recordField.options.prompt", defaultValue: "Option \(number)"
                ), locale: locale)
            }
            .font(Typography.body)
            .foregroundStyle(Palette.ink)
            .focused($focused, equals: index)
            .submitLabel(.next)
            .onSubmit(add)
            .padding(.horizontal, Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget + Spacing.xs, alignment: .leading)
            .background(Palette.sunken, in: shape)
            .fieldBorder(focused: focused == index, error: answers[index].count > maximumLength, in: shape)
            .accessibilityIdentifier("fieldEditor.answer.\(index)")
            Button { remove(index) } label: {
                Image(icon: .trash)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink2)
                    .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(spoken: LocalizedStringResource(
                "recordField.options.delete", defaultValue: "Delete option \(number)"
            ), locale: locale))
            .accessibilityIdentifier("fieldEditor.answer.\(index).delete")
        }
    }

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
