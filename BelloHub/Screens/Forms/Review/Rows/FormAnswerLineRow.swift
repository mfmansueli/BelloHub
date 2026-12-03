//
//  FormAnswerLineRow.swift
//  BelloHub
//

import SwiftUI

/// One question of an answer on its line (D163, F1): pink where it changed, with what it said before under it, hollow
/// where there is no answer, and the points it added at the end. Under one answer, "Always remember"; under a kept one,
/// "In the record".
struct FormAnswerLineRow: View {
    let line: FormAnswerLine
    var isLast = false
    var isKept = false
    /// Nil hides "Always remember".
    var rememberTitle: LocalizedStringKey?
    var onRemember: () -> Void = {}

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var dot: TimelineDot {
        if line.isChanged { return .changed }
        return line.answer == nil ? .hollow : .area(.clients)
    }

    var body: some View {
        TimelineRow(dot: dot, isLast: isLast) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                words
                if isKept {
                    StatusChip(label: "formReview.inRecord", style: StatusPalette.finalized)
                        .accessibilityIdentifier("formReview.inRecord.\(line.id.uuidString)")
                }
                if let rememberTitle {
                    Button(rememberTitle, action: onRemember)
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("formReview.remember")
                }
            }
        }
    }

    private var words: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Spacing.row))
        return layout {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                question
                Text(verbatim: line.answer ?? noAnswer)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(line.answer == nil ? Palette.ink2 : Palette.ink)
                ForEach(notes, id: \.self) { note in
                    Text(verbatim: note)
                        .font(Typography.footnote)
                        .foregroundStyle(line.isChanged ? IconTile.Area.forms.icon : Palette.ink2)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if let points = line.points {
                Text(points, format: .number.sign(strategy: .always()).locale(locale))
                    .font(Typography.bodyStrong)
                    .foregroundStyle(IconTile.Area.forms.icon)
                    .monospacedDigit()
                    .accessibilityLabel(Text(LocalizedStringResource(
                        "formReview.compare.pointsOnly", defaultValue: "\(points) points"
                    )))
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formReview.answer.\(line.id.uuidString)")
    }

    private var question: some View {
        let text = line.question
        return Group {
            if line.isOptional {
                Text(LocalizedStringResource("formReview.answers.optional", defaultValue: "\(text) (optional)"))
            } else {
                Text(verbatim: text)
            }
        }
        .font(Typography.meta)
        .foregroundStyle(Palette.ink2)
    }

    private var noAnswer: String { LocalizedStringResource("formReview.noAnswer").resolved(in: locale) }

    /// What it said before, and that she rewrote the question or the answer between the two: never shown as the same
    /// silently.
    private var notes: [String] {
        guard let compared = line.compared else { return [] }
        var notes: [String] = []
        if let before = compared.before ?? (line.isChanged ? noAnswer : nil), line.isChanged {
            notes.append(LocalizedStringResource(
                "formReview.before", defaultValue: "Before: \(BidiIsolate.wrap(before))"
            ).resolved(in: locale))
        }
        if let earlier = compared.earlierQuestion {
            notes.append(LocalizedStringResource(
                "formReview.compare.earlierQuestion",
                defaultValue: "You reworded this question. Before: \(BidiIsolate.wrap(earlier))"
            ).resolved(in: locale))
        }
        if compared.answerReworded, let before = compared.before {
            notes.append(LocalizedStringResource(
                "formReview.compare.earlierAnswer",
                defaultValue: "You reworded this answer. Before: \(BidiIsolate.wrap(before))"
            ).resolved(in: locale))
        }
        return notes
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        FormAnswerLineRow(line: FormAnswerLine(
            id: UUID(), question: "How has your skin felt?", isOptional: false, answer: "A bit tight",
            compared: nil, points: 1
        ))
        FormAnswerLineRow(line: FormAnswerLine(
            id: UUID(), question: "Any new product?", isOptional: true, answer: nil, compared: nil, points: nil
        ), isLast: true)
    }
    .padding()
    .background(Palette.bg)
}
#endif
