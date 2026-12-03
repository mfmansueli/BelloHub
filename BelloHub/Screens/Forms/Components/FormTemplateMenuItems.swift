//
//  FormTemplateMenuItems.swift
//  BelloHub
//

import SwiftUI

/// The profession's templates as the items of a native menu, each with what it has.
struct FormTemplateMenuItems: View {
    let templates: [FormTemplate]
    let onPick: (FormTemplate) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Section {
            ForEach(templates) { template in
                Button { onPick(template) } label: {
                    // Loose, not in a Label: a menu shows the second text of a Label's title nowhere.
                    Text(verbatim: template.form.title)
                    Text(verbatim: FormsWording.formSummary(template.form, locale: locale))
                    Image(icon: .document)
                }
                .accessibilityIdentifier("formsNew.template.\(template.key)")
            }
        } header: {
            Text("forms.section.templates")
        }
    }
}
