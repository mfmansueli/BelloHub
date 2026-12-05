//
//  View+RecordFieldEditor.swift
//  BelloHub
//

import SwiftUI

private struct RecordFieldEditorPresenter: ViewModifier {
    @Binding var field: RecordFieldSetting?
    /// Made fresh and read again each time it opens, so it never writes back an older copy of her fields.
    @State private var viewModel: RecordTemplateViewModel?
    @State private var mode: FieldEditorMode?
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(ToastService.self) private var toasts: ToastService?

    func body(content: Content) -> some View {
        content
            .onChange(of: field?.key) { _, _ in open() }
            .belloSheet(item: $mode, onDismiss: { field = nil }, content: { mode in
                if let viewModel { FieldEditorSheet(mode: mode, viewModel: viewModel) }
            })
    }

    private func open() {
        guard let field, let profile else { return }
        let model = RecordTemplateViewModel.door(
            profile: profile, services: vault?.repository, toasts: toasts, profession: field.profession
        )
        viewModel = model
        Task {
            await model.loadAsync()
            mode = .edit(model.current(field.key) ?? field)
        }
    }
}

extension View {
    /// The editor of one field over this screen (switch it on again, its name and options).
    func recordFieldEditor(_ field: Binding<RecordFieldSetting?>) -> some View {
        modifier(RecordFieldEditorPresenter(field: field))
    }
}
