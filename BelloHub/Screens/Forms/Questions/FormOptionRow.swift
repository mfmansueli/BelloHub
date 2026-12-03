//
//  FormOptionRow.swift
//  BelloHub
//

import SwiftUI

/// One answer in the question editor: the handle to drag, its words edited in place (Yes and No are fixed, in her
/// language) and, on a form that adds up points, what it adds, at the end of the row. Several indicators, and the
/// accessibility text sizes, put the points under the words, each with its name. Only she sees them.
struct FormOptionRow: View {
    @Binding var option: FormOption
    let number: Int
    let isYesNo: Bool
    /// Empty when the answers give no points.
    let indicators: [FormIndicator]
    let isMovable: Bool
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var answerLabel: Text {
        Text(LocalizedStringResource("formQuestion.answer.prompt", defaultValue: "Answer \(number)"))
    }

    private var words: String { FormsWording.optionText(id: option.id, text: option.text, locale: locale) }

    private var pointsUnder: Bool { indicators.count > 1 || dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        HStack(spacing: Spacing.row) {
            if isMovable {
                Image(icon: .grip)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink3)
                    .frame(minHeight: Spacing.touchTarget)
                    .contentShape(Rectangle())
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: Spacing.sm) {
                text
                if pointsUnder {
                    ForEach(indicators) { indicator in
                        points(
                            indicator,
                            label: indicators.count > 1 ? Text(verbatim: indicator.name) : Text("formQuestion.value")
                        )
                    }
                }
            }
            if !pointsUnder, let indicator = indicators.first { points(indicator, label: nil) }
        }
        .padding(.vertical, Spacing.xs)
    }

    // MARK: - Parts

    @ViewBuilder
    private var text: some View {
        if isYesNo {
            Text(verbatim: words)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        } else {
            InlineTextField(
                text: $option.text, label: answerLabel, prompt: answerLabel, style: .plain,
                font: Typography.bodyStrong, identifier: "formQuestion.answer.\(number)"
            )
        }
    }

    private func points(_ indicator: FormIndicator, label: Text?) -> some View {
        FormPointsField(
            label: label, spokenLabel: spokenLabel(for: indicator),
            points: Binding(
                get: { option.points(for: indicator.id) },
                set: { option.setPoints($0, for: indicator.id) }
            ),
            identifier: "formQuestion.answer.\(number).value.\(indicator.id.uuidString)"
        )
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
