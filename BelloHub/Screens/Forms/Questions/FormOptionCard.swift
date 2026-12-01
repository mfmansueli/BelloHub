//
//  FormOptionCard.swift
//  BelloHub
//

import SwiftUI

/// One answer in the question editor: its words (Yes and No are fixed, in her language), Delete, and on a form that
/// adds up points a value per indicator, from 0, that only she sees.
struct FormOptionCard: View {
    @Binding var option: FormOption
    let number: Int
    let isYesNo: Bool
    /// Empty when the answers give no points.
    let indicators: [FormIndicator]
    let canDelete: Bool
    let onDelete: () -> Void
    @Environment(\.locale) private var locale

    private var answerLabel: Text {
        Text(LocalizedStringResource("formQuestion.answer.prompt", defaultValue: "Answer \(number)"))
    }

    private var words: String { FormsWording.optionText(id: option.id, text: option.text, locale: locale) }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(spacing: Spacing.sm) {
                if isYesNo {
                    Text(verbatim: words)
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                } else {
                    InlineTextField(
                        text: $option.text, label: answerLabel, prompt: answerLabel,
                        identifier: "formQuestion.answer.\(number)"
                    )
                }
                if canDelete {
                    Button(action: onDelete) {
                        Image(icon: .trash).iconFont(17, weight: .semibold).foregroundStyle(Palette.ink2)
                            .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text("formQuestion.answer.delete"))
                    .accessibilityIdentifier("formQuestion.answer.\(number).delete")
                }
            }
            ForEach(indicators) { indicator in
                FormPointsField(
                    label: indicators.count > 1 ? Text(verbatim: indicator.name) : Text("formQuestion.value"),
                    spokenLabel: spokenLabel(for: indicator),
                    points: Binding(
                        get: { option.points(for: indicator.id) },
                        set: { option.setPoints($0, for: indicator.id) }
                    ),
                    identifier: "formQuestion.answer.\(number).value.\(indicator.id.uuidString)"
                )
            }
        }
        .padding(Spacing.row)
        .belloCard(cornerRadius: Radius.tile)
    }

    /// "Value for Comfortable", or "Value for Comfortable in Hydration" when the form has several indicators.
    private func spokenLabel(for indicator: FormIndicator) -> Text {
        let answer = words.isEmpty ? LocalizedStringResource("formQuestion.value").resolved(in: locale) : words
        guard indicators.count > 1 else {
            return Text(LocalizedStringResource("formQuestion.value.a11y", defaultValue: "Value for \(answer)"))
        }
        let name = indicator.name
        return Text(LocalizedStringResource(
            "formQuestion.value.a11yIn", defaultValue: "Value for \(answer) in \(name)"
        ))
    }
}
