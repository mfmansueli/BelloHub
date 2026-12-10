//
//  FormOfficeCard.swift
//  BelloHub
//

import SwiftUI

/// Her own block of the form, filled in on the client's answer (form import fidelity C6, D214): each line of the block
/// as the paper has it, a text field, a menu of the options, or a switch per option when several fit. Native controls
/// only. Kept with the review in her record; the client never sees these questions or what she writes.
struct FormOfficeCard: View {
    let questions: [CustomFormQuestion]
    @Binding var values: [UUID: FormAnswerValue]
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: Text("formReview.office.title"), placement: .inline)
            Text("formReview.office.detail")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: Spacing.md) {
                ForEach(Array(questions.enumerated()), id: \.element.id) { index, question in
                    field(question, identifier: "formReview.office.\(index + 1)")
                }
            }
            .padding(Spacing.md)
            .belloCard(cornerRadius: Radius.card)
            .environment(\.isOnMist, false)
        }
        .padding(.top, Spacing.lg)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formReview.office")
    }

    // MARK: - Fields

    @ViewBuilder
    private func field(_ question: CustomFormQuestion, identifier: String) -> some View {
        if question.kind == .multipleChoice {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(verbatim: question.text).font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                ForEach(question.options) { option in
                    ToggleRow(
                        title: words(option), isOn: chosen(option.id, in: question),
                        identifier: "\(identifier).\(option.id.uuidString)", insetsContent: false
                    )
                }
            }
        } else if question.kind.hasOptions {
            MenuRow(
                title: LocalizedStringResource("formReview.office.line", defaultValue: "\(question.text)"),
                selection: single(question), value: chosenWords(question), titleFont: Typography.body
            ) {
                Text("formReview.office.none").tag(UUID?.none)
                ForEach(question.options) { option in
                    Text(verbatim: words(option)).tag(Optional(option.id))
                }
            }
            .accessibilityIdentifier(identifier)
        } else {
            BelloNoteField(
                title: Text(verbatim: question.text), text: text(question), isSensitive: true, lines: 1...6,
                identifier: identifier
            )
        }
    }

    // MARK: - Bindings

    private func words(_ option: FormOption) -> String {
        FormsWording.optionText(id: option.id, text: option.text, locale: locale)
    }

    /// The chosen option's words, or "Not filled in".
    private func chosenWords(_ question: CustomFormQuestion) -> String {
        guard let id = values[question.id]?.choiceIDs.first, let option = question.option(id) else {
            return LocalizedStringResource("formReview.office.none").resolved(in: locale)
        }
        return words(option)
    }

    private func text(_ question: CustomFormQuestion) -> Binding<String> {
        Binding(
            get: { if case .text(let text) = values[question.id] { text } else { "" } },
            set: { values[question.id] = .text($0) }
        )
    }

    private func single(_ question: CustomFormQuestion) -> Binding<UUID?> {
        Binding(
            get: { values[question.id]?.choiceIDs.first },
            set: { values[question.id] = .choices($0.map { [$0] } ?? []) }
        )
    }

    private func chosen(_ id: UUID, in question: CustomFormQuestion) -> Binding<Bool> {
        Binding(
            get: { values[question.id]?.choiceIDs.contains(id) ?? false },
            set: { isOn in
                var ids = values[question.id]?.choiceIDs ?? []
                ids.removeAll { $0 == id }
                if isOn { ids.append(id) }
                values[question.id] = .choices(ids)
            }
        )
    }
}

#if DEBUG
#Preview {
    @Previewable @State var values: [UUID: FormAnswerValue] = [:]
    ScrollView {
        FormOfficeCard(questions: [
            CustomFormQuestion(text: "Distribution and symmetry", kind: .text, isForProfessional: true),
            CustomFormQuestion(text: "Seen in person", kind: .yesNo, options: [.yes, .no], isForProfessional: true)
        ], values: $values)
        .padding()
    }
}
#endif
