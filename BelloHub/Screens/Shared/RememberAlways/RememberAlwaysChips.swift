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
            if viewModel.loadFailed { unreadable } else { chips }
            status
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

    private var unreadable: some View {
        line {
            StatusLine(text: Text("rememberAlways.unreadable"), icon: .alert, tone: .attention)
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityIdentifier("rememberAlways.unreadable")
            Button { viewModel.reload() } label: { Text("clientProfile.error.retry") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("rememberAlways.reload")
        }
    }

    @ViewBuilder
    private var status: some View {
        if viewModel.failed != nil, !writes {
            line {
                StatusLine(text: Text("rememberAlways.failed"), icon: .alert, tone: .attention)
                    .frame(minHeight: Spacing.touchTarget)
                    .accessibilityIdentifier("rememberAlways.failed")
                Button { viewModel.retry() } label: { Text("clientProfile.error.retry") }
                    .buttonStyle(.belloLink)
                    .buttonLoading(viewModel.isWorking)
                    .accessibilityIdentifier("rememberAlways.retry")
            }
        } else if viewModel.lastLine != nil {
            line {
                StatusLine(
                    text: Text(spoken: LocalizedStringResource(
                        "rememberAlways.done", defaultValue: "It's now in About \(firstName)."
                    ), locale: locale),
                    icon: .check, tone: .info
                )
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityIdentifier("rememberAlways.done")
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

    /// What happened and what she can do about it, on one line while they fit (10R, 10U).
    private func line(@ViewBuilder _ content: () -> some View) -> some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: 0, wrapsLongChildren: true) { content() }
    }
}
