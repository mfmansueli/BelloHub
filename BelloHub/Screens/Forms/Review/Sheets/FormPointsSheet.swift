//
//  FormPointsSheet.swift
//  BelloHub
//

import SwiftUI

/// The whole sum behind a result: each answer that added points, what added none (a zero, or no answer), her ranges,
/// and that they are hers and not a diagnosis.
struct FormPointsSheet: View {
    let results: [FormReviewContent.Result]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    ForEach(results) { result in
                        FormResultCard(result: result, showsName: results.count > 1)
                        FormCountedList(result: result)
                        FormUncountedList(result: result)
                        Text(rangesLine(result))
                            .font(Typography.footnote)
                            .foregroundStyle(Palette.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("formReview.ranges.\(result.id.uuidString)")
                    }
                    FooterNote(text: "formReview.result.private", icon: .lock)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("formReview.points.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("formReview.points.close")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        .accessibilityIdentifier("formReview.points")
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    /// "Your ranges: Low 0–3 · Medium 4–7 · High 8 or more".
    private func rangesLine(_ result: FormReviewContent.Result) -> LocalizedStringResource {
        let list = result.ranges.map { line -> String in
            let lower = line.lower
            guard let upper = line.upper else {
                return LocalizedStringResource(
                    "formReview.result.rangeOrMore", defaultValue: "\(line.name) \(lower) or more"
                ).resolved(in: locale)
            }
            return LocalizedStringResource(
                "formReview.result.rangeBounds", defaultValue: "\(line.name) \(lower)–\(upper)"
            ).resolved(in: locale)
        }
        .joined(separator: " · ")
        return LocalizedStringResource("formReview.result.ranges", defaultValue: "Your ranges: \(list)")
    }
}
