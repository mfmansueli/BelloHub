//
//  VisitFieldEditor.swift
//  BelloHub
//

import SwiftUI

/// Edit and Delete of a field she made, from its row on the visit's line (D163, R6), with Record fields' own sheet and
/// rules. The form follows her template at once, and what she wrote stays.
struct VisitFieldEditor: ViewModifier {
    let form: TreatmentFlowViewModel
    @Binding var field: TreatmentFormField?

    @State private var editor: Editor?
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(ToastService.self) private var toasts: ToastService?

    /// The sheet and its model, made fresh each time, so it never writes back an older copy of her template.
    private struct Editor: Identifiable {
        let mode: FieldEditorMode
        let model: RecordTemplateViewModel

        var id: String { mode.id }
    }

    func body(content: Content) -> some View {
        content
            .onChange(of: field) { _, chosen in
                if let chosen { open(chosen) }
            }
            .onChange(of: form.profile.template) { _, _ in form.buildFieldsKeepingAnswers() }
            .belloSheet(item: $editor) { editor in
                FieldEditorSheet(mode: editor.mode, viewModel: editor.model)
                    .task { await editor.model.loadAsync() }
            }
    }

    private func open(_ chosen: TreatmentFormField) {
        field = nil
        guard let setting = form.fieldSetting(chosen) else { return }
        let model = RecordTemplateViewModel.door(
            profile: form.profile, services: vault?.repository, toasts: toasts, profession: setting.profession
        )
        editor = Editor(mode: .edit(setting), model: model)
    }
}
