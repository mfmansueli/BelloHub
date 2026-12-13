//
//  RememberAlwaysSheet.swift
//  BelloHub
//

import SwiftUI

/// "Keep on record" from a visit's details and the Saved screen (14Q, CV-RE3, D307): the same title, subtitle and
/// mist as the sheet from an answer (`KeepOnRecordSheet`). Each tap is kept at once, so its corner only closes.
struct RememberAlwaysSheet: View {
    @State private var viewModel: RememberAlwaysViewModel
    let firstName: String
    /// The line the last tap wrote, when it closes; the screen says so with Undo.
    let onClose: (RememberedLine?) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(viewModel: RememberAlwaysViewModel, firstName: String, onClose: @escaping (RememberedLine?) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.firstName = firstName
        self.onClose = onClose
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    if !viewModel.loadFailed {
                        Text(viewModel.candidates.isEmpty ? "rememberAlways.hint.empty" : "rememberAlways.hint")
                            .font(Typography.body)
                            .foregroundStyle(Palette.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    RememberAlwaysChips(viewModel: viewModel, firstName: firstName)
                    RememberAlwaysFootnote(firstName: firstName)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .onClientMist(viewModel.client?.id)
            .navigationTitle(Text("keepOnRecord.title"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationSubtitle(Text(LocalizedStringResource(
                "clientRecord.about.title", defaultValue: "About \(firstName)"
            ).localized(in: locale)))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("rememberAlways.close")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        .accessibilityIdentifier("rememberAlways.sheet")
        .onDisappear { onClose(viewModel.lastLine) }
    }
}
