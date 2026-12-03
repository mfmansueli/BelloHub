//
//  ProfessionEditView.swift
//  BelloHub
//

import SwiftUI

/// 7.1b Account, Profession (D115): the setup's profession cards (`ProfessionChoiceGrid`), a line saying what the
/// choice changes, and Save in the toolbar. It changes the record suggestions from now on, never what she already has.
struct ProfessionEditView: View {
    @State private var viewModel: ProfessionEditViewModel
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss

    init(profile: ProfileService, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: ProfessionEditViewModel(profile: profile, toasts: toasts))
    }

    private var entries: [ProfessionEntry] {
        let catalog = try? ProfessionCatalog.loadBundled(localization: AppLocalization(resolving: locale))
        return catalog?.entries ?? []
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("profession.subtitle")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                if let message = viewModel.errorMessage {
                    // A runtime message is text, never a key (D125: the save-error card).
                    ErrorNotice(message: message)
                        .accessibilityIdentifier("profession.error")
                }
                ProfessionChoiceGrid(
                    entries: entries, isSelected: viewModel.isSelected, identifierPrefix: "profession",
                    onToggle: viewModel.toggle
                )
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
        .navigationTitle(Text("account.field.profession"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) { save() }
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("profession.saveButton")
            }
        }
    }

    private func save() {
        Task {
            if await viewModel.saveAsync() { dismiss() }
        }
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: InMemoryClientRecordRepository())
    NavigationStack {
        ProfessionEditView(profile: ProfileService(vault: vault))
    }
}
#endif
