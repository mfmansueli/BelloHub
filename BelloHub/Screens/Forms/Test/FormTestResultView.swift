//
//  FormTestResultView.swift
//  BelloHub
//

import SwiftUI

/// The end of the test: what the client sees, and what only she sees with these answers.
struct FormTestResultView: View {
    let form: CustomForm
    let answers: [FormAnswer]
    let again: () -> Void
    /// "Go back and save"; nil shows only "Test again".
    let back: (() -> Void)?
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("formTest.end.title")
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("formTest.end")
                    Text("formTest.end.message").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .fixedSize(horizontal: false, vertical: true)
                if results.isEmpty {
                    StatusLine(text: Text("formTest.end.noPoints"), icon: .info)
                        .accessibilityIdentifier("formTest.noPoints")
                }
                ForEach(results) { result in
                    FormResultCard(
                        result: result, showsName: results.count > 1, eyebrow: "formTest.end.result", showsNote: false
                    )
                    FormCountedList(result: result, title: "formReview.counted.title")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formTest.result")
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Spacing.sm) {
                Button(action: again) {
                    Label { Text("formTest.again") } icon: { Image(icon: .refresh) }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("formTest.again")
                if let back {
                    Button(action: back) { Text("formTest.backAndSave") }
                        .buttonStyle(.belloPrimary)
                        .accessibilityIdentifier("formTest.backAndSave")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .background(Palette.bg)
            .motionBar()
        }
    }

    private var results: [FormReviewContent.Result] {
        FormReviewContent.results(answers: answers, form: form, words: FormsWording.reviewWords(locale: locale))
    }
}
