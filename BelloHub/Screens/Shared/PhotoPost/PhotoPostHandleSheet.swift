//
//  PhotoPostHandleSheet.swift
//  BelloHub
//

import SwiftUI

/// The place for her @, one tap from the post: Account's field, kept in the same profile (D143o).
struct PhotoPostHandleSheet: View {
    let viewModel: PhotoPostViewModel
    @State private var text = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    SocialHandleField(text: $text, identifier: "photoPost.handle.field")
                    if let message = viewModel.handleError {
                        ErrorNotice(message: message).accessibilityIdentifier("photoPost.handle.error")
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text("photoPost.handle.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() }
                        .accessibilityIdentifier("photoPost.handle.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .sheetPrimaryAction(
                Text("fieldEditor.save"), identifier: "photoPost.handle.saveButton",
                isLoading: viewModel.isSavingHandle, isEnabled: SocialHandle.normalized(text) != nil, action: save
            )
        }
        .presentationDetents([.medium, .large])
        .onDisappear { viewModel.clearHandleError() }
    }

    private func save() {
        Task {
            if await viewModel.saveHandle(text) { dismiss() }
        }
    }
}
