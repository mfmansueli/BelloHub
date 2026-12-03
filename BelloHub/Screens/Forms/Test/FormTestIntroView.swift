//
//  FormTestIntroView.swift
//  BelloHub
//

import SwiftUI

/// Where the client starts: the title, her introduction, and how many questions and minutes.
struct FormTestIntroView: View {
    let page: PublicForm
    let start: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(verbatim: page.title)
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("formTest.intro.title")
                if !CustomFormRules.trimmed(page.details).isEmpty {
                    Text(verbatim: page.details)
                        .font(Typography.body)
                        .foregroundStyle(Palette.ink)
                        .accessibilityIdentifier("formTest.intro.details")
                }
                Text(verbatim: length)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("formTest.intro.length")
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formTest.intro")
        .safeAreaInset(edge: .bottom) {
            FormTestFooter(title: "formTest.start", identifier: "formTest.start", action: start)
        }
    }

    private var length: String {
        let minutes = FormPageRules.minutes(for: page)
        return [
            FormLinkWords.questions(page.questions.count, locale: locale),
            LocalizedStringResource("formTest.minutes", defaultValue: "about \(minutes) minutes").resolved(in: locale)
        ].joined(separator: " · ")
    }
}
