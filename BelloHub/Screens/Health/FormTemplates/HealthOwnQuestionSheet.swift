//
//  HealthOwnQuestionSheet.swift
//  BelloHub
//

import SwiftUI

/// "Your question" (canvas 12.2): the question, how she wants it answered (yes or no, choices, text), its choices, and
/// how the client sees it. Saving puts it in "Your questions"; saving the health form then makes a new version, and
/// forms already answered do not change.
struct HealthOwnQuestionSheet: View {
    @State private var question: HealthOwnQuestion
    /// Set by Delete until she answers its question (D363).
    @State private var pendingDeletion: HealthOwnQuestion?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    let isNew: Bool
    let onSave: (HealthOwnQuestion) -> Void
    let onDelete: () -> Void

    init(
        question: HealthOwnQuestion, isNew: Bool, onSave: @escaping (HealthOwnQuestion) -> Void,
        onDelete: @escaping () -> Void
    ) {
        _question = State(initialValue: question)
        self.isNew = isNew
        self.onSave = onSave
        self.onDelete = onDelete
    }

    private var cleaned: HealthOwnQuestion? {
        HealthFormTemplateRules.cleaned([question]).first
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField(text: $question.prompt, axis: .vertical) { Text("formTemplates.own.prompt") }
                        .font(Typography.bodyStrong)
                        .accessibilityIdentifier("formTemplates.own.text")
                } header: {
                    Text("formTemplates.own.questionHeader")
                }
                Section {
                    SegmentedChoiceRow(
                        title: "formTemplates.own.kindHeader", selection: kindBinding,
                        options: HealthOwnQuestionWording.kinds,
                        label: { HealthOwnQuestionWording.kind($0).resolved(in: locale) },
                        identifier: "formTemplates.own.kind"
                    )
                }
                if question.kind == .choices { optionsSection }
                if question.kind == .yesNo { detailsSection }
                requiredSection
                previewSection
                if !isNew {
                    Section {
                        Button(role: .destructive) {
                            pendingDeletion = question
                        } label: {
                            Text("formTemplates.own.delete")
                        }
                        .healthOwnQuestionDeletionDialog($pendingDeletion) { _ in
                            onDelete()
                            dismiss()
                        }
                        .accessibilityIdentifier("formTemplates.own.delete")
                    }
                }
            }
            .navigationTitle(Text("formTemplates.own.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("formTemplates.own.close")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        if let cleaned { onSave(cleaned) }
                        dismiss()
                    }
                    .disabled(cleaned == nil)
                    .accessibilityIdentifier("formTemplates.own.save")
                }
            }
        }
    }

    private var optionsSection: some View {
        Section {
            ForEach($question.options) { $option in
                TextField(text: optionName($option)) { Text("formTemplates.own.optionPrompt") }
                    .accessibilityIdentifier("formTemplates.own.option")
            }
            .onDelete { question.options.remove(atOffsets: $0) }
            Button {
                question.options.append(HealthOption(key: Self.nextOptionKey(question.options), name: ""))
            } label: {
                Label { Text("formTemplates.own.addOption") } icon: { Image(icon: .plus) }
            }
            .accessibilityIdentifier("formTemplates.own.addOption")
        } header: {
            Text("formTemplates.own.options")
        }
    }

    /// "If yes, ask for details" (12.2, D198): a yes opens a text field on the booking page.
    private var detailsSection: some View {
        Section {
            ToggleRow(
                title: LocalizedStringResource("formTemplates.own.asksDetails").resolved(in: locale),
                subtitle: LocalizedStringResource("formTemplates.own.asksDetails.hint").resolved(in: locale),
                isOn: $question.asksDetails, identifier: "formTemplates.own.asksDetails", insetsContent: false
            )
        }
    }

    /// "Required" (12.2): the booking page waits for an answer before it sends the form.
    private var requiredSection: some View {
        Section {
            ToggleRow(
                title: LocalizedStringResource("formTemplates.own.required").resolved(in: locale),
                isOn: $question.isRequired, identifier: "formTemplates.own.required", insetsContent: false
            )
        } footer: {
            Text("formTemplates.own.required.hint")
        }
    }

    /// "How the client sees it": her question and its answers, as the booking page lists them.
    private var previewSection: some View {
        Section {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(verbatim: question.prompt.isEmpty ? " " : question.prompt)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                if let answers = previewAnswers {
                    Text(verbatim: answers).font(Typography.footnote).foregroundStyle(Palette.ink2)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("formTemplates.own.preview")
        } header: {
            Text("formTemplates.own.previewHeader")
        }
    }

    private var previewAnswers: String? {
        switch question.kind {
        case .yesNo:
            [LocalizedStringResource("health.answer.yes"), LocalizedStringResource("health.answer.no")]
                .map { $0.resolved(in: locale) }.joined(separator: " · ")
        case .choices:
            question.options.map(\.name).filter { !$0.isEmpty }.joined(separator: " · ")
        case .text:
            nil
        }
    }

    private var kindBinding: Binding<HealthQuestionKind> {
        Binding(
            get: { question.kind },
            set: { kind in
                question.kind = kind
                if kind != .yesNo { question.asksDetails = false }
                if kind == .choices, question.options.isEmpty {
                    question.options = [HealthOption(key: "o1", name: ""), HealthOption(key: "o2", name: "")]
                }
            }
        )
    }

    private func optionName(_ option: Binding<HealthOption>) -> Binding<String> {
        Binding(
            get: { option.wrappedValue.name },
            set: { option.wrappedValue = HealthOption(key: option.wrappedValue.key, name: $0) }
        )
    }

    /// "o" and the next free number: a choice keeps its key when she rewords it, so answers still find it.
    static func nextOptionKey(_ options: [HealthOption]) -> String {
        let used = options.compactMap { Int($0.key.dropFirst()) }
        return "o\((used.max() ?? 0) + 1)"
    }
}
