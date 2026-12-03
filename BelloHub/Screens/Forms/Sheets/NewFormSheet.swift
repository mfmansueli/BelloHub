//
//  NewFormSheet.swift
//  BelloHub
//

import SwiftUI

/// "Create form" (FORMS-A): Blank first, then the templates of her professions. Picking one closes the sheet and the
/// builder opens with the draft; nothing is stored until she saves there.
struct NewFormSheet: View {
    let templates: [FormTemplate]
    /// Nil is Blank.
    let onPick: (FormTemplate?) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                ListCard {
                    Button { onPick(nil) } label: {
                        SettingsRow(
                            icon: .plus, tint: .neutral, title: Text("formsNew.blank"),
                            subtitle: Text("formsNew.blank.hint"), showsChevron: true
                        )
                    }
                    .buttonStyle(.belloRow)
                    .accessibilityIdentifier("formsNew.blank")
                }
                if !templates.isEmpty {
                    SettingsSection(title: "forms.section.templates") {
                        ListCard {
                            ForEach(templates) { template in
                                Button { onPick(template) } label: {
                                    SettingsRow(
                                        icon: .document, tint: .neutral, title: Text(verbatim: template.form.title),
                                        subtitle: Text(verbatim: summary(template)),
                                        showsChevron: true
                                    )
                                }
                                .buttonStyle(.belloRow)
                                .accessibilityHint(Text("forms.template.use.hint"))
                                .accessibilityIdentifier("formsNew.template.\(template.key)")
                            }
                        }
                        Text("forms.templates.footer")
                            .font(Typography.footnote)
                            .foregroundStyle(Palette.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            SheetHeader(title: "formsNew.title", closeLabel: "common.close", closeIdentifier: "formsNew.close") {
                dismiss()
            }
            .padding(.bottom, Spacing.sm)
            .background(Palette.bg)
        }
        .background(Palette.bg)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private func summary(_ template: FormTemplate) -> String {
        FormsWording.formSummary(template.form, locale: locale)
    }
}
