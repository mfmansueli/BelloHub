//
//  FormTemplatePreviewPage.swift
//  BelloHub
//

import SwiftUI

/// One template, whole, before she uses it (D188, A3; A20a): its questions and how long the client takes, with "Use
/// this template", which makes her own copy. Pushed from the gallery (`FormGallerySheet`).
struct FormTemplatePreviewPage: View {
    let template: FormTemplate
    let needsPro: Bool
    let onUse: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    WordFitTitle(text: template.form.title)
                        .accessibilityIdentifier("formTemplate.title")
                    Text(verbatim: FormsWording.templateLength(template.form, locale: locale))
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                }
                .fixedSize(horizontal: false, vertical: true)
                ListCard(dividerInset: Spacing.md) {
                    ForEach(Array(template.form.questions.enumerated()), id: \.element.id) { index, question in
                        ListRowContent(title: Text(verbatim: question.text), leadingIsGlyph: true) {
                            NumberBadge(number: index + 1)
                        } details: {
                            Text(verbatim: FormsWording.templateLine(question, locale: locale))
                        }
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.row)
                        .accessibilityElement(children: .combine)
                    }
                }
                .environment(\.isOnMist, false)
                StatusLine(text: Text("formTemplate.copyNote"), icon: .copy)
                    .accessibilityIdentifier("formTemplate.copyNote")
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formTemplate.preview")
        .onClientMist(nil)
        .navigationTitle(Text("formTemplate.title"))
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) { useButton }
    }

    private var useButton: some View {
        FloatingDock {
            Button(action: onUse) {
                HStack(spacing: Spacing.sm) {
                    Text("formTemplate.use")
                    if needsPro { LabelBadge(text: Text("forms.pro.badge"), isQuiet: true, icon: .lock) }
                }
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("formTemplate.use")
        }
    }
}
