//
//  ProfessionEditView.swift
//  BelloHub
//

import SwiftUI

/// 7.1b Account, Profession on the mist (MR-A2, D330): a line saying what the choice changes, then the same checked
/// list as the setup (`ProfessionChoiceList`). Each tap saves; the last profession cannot be unchecked, and the list
/// says so under it. It changes the record suggestions from now on, never what she already has.
struct ProfessionEditView: View {
    @State private var viewModel: ProfessionEditViewModel
    @Environment(\.locale) private var locale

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
                    FailureNotice(message: message)
                        .accessibilityIdentifier("profession.error")
                }
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    ProfessionChoiceList(
                        entries: entries, isSelected: viewModel.isSelected, identifierPrefix: "profession",
                        onToggle: viewModel.toggle
                    )
                    .disabled(viewModel.isSaving)
                    if viewModel.needsOne {
                        Text("profession.needOne")
                            .font(Typography.footnote).foregroundStyle(Palette.coralText)
                            .padding(.horizontal, Spacing.md)
                            .accessibilityIdentifier("profession.needOne")
                    }
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.xl)
        }
        .screenMist()
        .navigationTitle(Text("account.field.profession"))
        .navigationBarTitleDisplayMode(.inline)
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
