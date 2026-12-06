//
//  FormTemplatePreviewSheet.swift
//  BelloHub
//

import SwiftUI

/// "From a template" and a template's card (D188, A3; canvas formularios-refino item 2): the whole template in a sheet
/// before she uses it, its questions and how long the client takes, with "Use this template", which makes her own copy
/// in the builder. Opened from the door it starts on the list of her profession's templates; from a card, on that
/// template. Looking is free on every plan; using needs Pro (D121), which the host checks.
struct FormTemplatePreviewSheet: View {
    let templates: [FormTemplate]
    /// The template to open on; nil starts on the list.
    let start: FormTemplate?
    let needsPro: Bool
    let onUse: (FormTemplate) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            Group {
                if let start {
                    preview(start)
                } else {
                    list
                }
            }
            .navigationDestination(for: FormTemplate.self) { preview($0) }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - List

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                ListCard {
                    ForEach(templates) { template in
                        NavigationLink(value: template) {
                            ListRowContent(title: Text(verbatim: template.form.title), accessories: [.chevron]) {
                                IconTile(icon: .document, area: .forms)
                            } details: {
                                Text(verbatim: FormsWording.formSummary(template.form, locale: locale))
                                ForEach(FormsWording.peek(template.form), id: \.self) { Text(verbatim: $0) }
                            }
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.row)
                            .contentShape(Rectangle())
                            .accessibilityElement(children: .combine)
                        }
                        .buttonStyle(.belloRow)
                        .accessibilityIdentifier("formTemplate.row.\(template.key)")
                    }
                }
                .environment(\.isOnMist, false)
                Text("forms.templates.footer")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formTemplate.list")
        .onClientMist(nil)
        .navigationTitle(Text("formTemplate.list.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { closeItem }
    }

    // MARK: - Preview

    private func preview(_ template: FormTemplate) -> some View {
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
        .toolbar { if start != nil { closeItem } }
        .safeAreaInset(edge: .bottom) { useButton(template) }
    }

    private func useButton(_ template: FormTemplate) -> some View {
        FloatingDock {
            Button {
                onUse(template)
                dismiss()
            } label: {
                HStack(spacing: Spacing.sm) {
                    Text("formTemplate.use")
                    if needsPro { LabelBadge(text: Text("forms.pro.badge"), isQuiet: true, icon: .lock) }
                }
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("formTemplate.use")
        }
    }

    @ToolbarContentBuilder
    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { dismiss() }
                .accessibilityIdentifier("formTemplate.close")
                .keyboardShortcut(.cancelAction)
        }
    }
}
