//
//  FormTestIntroView.swift
//  BelloHub
//

import SwiftUI

/// Where the client starts, as her page shows it (D188, E): first the message the client gets with the link, then her
/// name on top, the title, her introduction, how many questions and minutes, and that the answers are sealed for her
/// alone.
struct FormTestIntroView: View {
    let page: PublicForm
    /// Who the client sees the form from; empty draws no name.
    var professionalName = ""
    let start: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                message
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if !name.isEmpty { sender }
                    WordFitTitle(text: page.title)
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
                    if !name.isEmpty {
                        StatusLine(text: Text(sealedWords), icon: .lock)
                            .accessibilityIdentifier("formTest.intro.sealed")
                    }
                }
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

    // MARK: - Parts

    /// The message the client gets, before the page (canvas item 7: "Before starting, she sees the message").
    private var message: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "formTest.message.title", placement: .inline)
            MessageBubble {
                Text(verbatim: messageWords)
                    .font(Typography.callout)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("formTest.message")
            }
        }
    }

    private var sender: some View {
        HStack(spacing: Spacing.sm) {
            Avatar(name: name, id: name, size: 32)
                .accessibilityHidden(true)
            Text(verbatim: name)
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink)
        }
        .accessibilityIdentifier("formTest.intro.sender")
    }

    // MARK: - Words

    private var name: String { CustomFormRules.trimmed(professionalName) }

    private var messageWords: String {
        FormLinkMessage.sentence(
            clientName: LocalizedStringResource("formTest.message.client").resolved(in: locale),
            professionalName: name, formTitle: page.title, isHealth: false,
            localization: AppLocalization(locale: locale)
        )
    }

    private var sealedWords: String {
        let first = BidiIsolate.wrap(name.split(separator: " ").first.map(String.init) ?? name)
        return LocalizedStringResource(
            "formTest.intro.sealed",
            defaultValue: """
            Your answers are sealed on this device before they leave. Only \(first) can read them.
            """
        ).resolved(in: locale)
    }

    private var length: String {
        let minutes = FormPageRules.minutes(for: page)
        return [
            FormLinkWords.questions(page.questions.count, locale: locale),
            LocalizedStringResource("formTest.minutes", defaultValue: "about \(minutes) minutes").resolved(in: locale)
        ].joined(separator: " · ")
    }
}
