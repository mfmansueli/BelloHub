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
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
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
            status
        }
        .task { await viewModel.load() }
        .belloSheet(isPresented: $writes, onDismiss: viewModel.dismissFailure) {
            RememberWriteSheet(firstName: firstName) { await viewModel.write($0) }
        }
    }

    @ViewBuilder
    private var status: some View {
        if viewModel.failed != nil, !writes {
            VStack(alignment: .leading, spacing: 0) {
                StatusLine(text: Text("rememberAlways.failed"), icon: .alert, tone: .attention)
                    .accessibilityIdentifier("rememberAlways.failed")
                Button { viewModel.retry() } label: { Text("clientProfile.error.retry") }
                    .buttonStyle(.belloLink)
                    .buttonLoading(viewModel.isWorking)
                    .accessibilityIdentifier("rememberAlways.retry")
            }
        } else if viewModel.lastLine != nil {
            VStack(alignment: .leading, spacing: 0) {
                StatusLine(
                    text: Text(spoken: LocalizedStringResource(
                        "rememberAlways.done", defaultValue: "It is now in About \(firstName)."
                    ), locale: locale),
                    icon: .check
                )
                .accessibilityIdentifier("rememberAlways.done")
                FlowLayout(spacing: Spacing.lg, lineSpacing: 0) {
                    Button { viewModel.undo() } label: { Text("toast.action.undo") }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("rememberAlways.undo")
                    if let onSee {
                        Button(action: onSee) { Text("rememberAlways.see") }
                            .buttonStyle(.belloLink)
                            .accessibilityIdentifier("rememberAlways.see")
                    }
                }
            }
        }
    }
}
