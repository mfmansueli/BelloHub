//
//  RememberAlwaysChips.swift
//  BelloHub
//

import SwiftUI

/// The day's answers as chips, nothing chosen, "Write" last, and under them what the last tap did.
struct RememberAlwaysChips: View {
    @Bindable var viewModel: RememberAlwaysViewModel
    let firstName: String
    /// Opens About; nil where it cannot.
    var onSee: (() -> Void)?
    @State private var writes = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if !viewModel.loadFailed { chips }
            RememberAlwaysStatus(viewModel: viewModel, firstName: firstName, onSee: onSee, hidesFailure: writes)
        }
        .task { await viewModel.load() }
        .belloSheet(isPresented: $writes, onDismiss: viewModel.dismissFailure) {
            RememberWriteSheet(firstName: firstName) { await viewModel.write($0) }
        }
    }

    private var chips: some View {
        // The capsules are 36 pt high inside 44 pt targets, so the rows need no space of their own.
        FlowLayout(spacing: Spacing.sm, lineSpacing: 0, wrapsLongChildren: true) {
            ForEach(viewModel.candidates) { candidate in
                let isOn = viewModel.isRemembered(candidate)
                Button { viewModel.tap(candidate) } label: { Text(verbatim: candidate.value) }
                    .buttonStyle(.belloOptionChip(selected: isOn))
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                    .accessibilityIdentifier("rememberAlways.chip.\(candidate.id)")
            }
            Button { writes = true } label: {
                Label { Text("rememberAlways.write") } icon: { Image(icon: .plus) }
            }
            .buttonStyle(.belloAddChip)
            .accessibilityIdentifier("rememberAlways.write")
        }
        .controlSize(.small)
    }
}
