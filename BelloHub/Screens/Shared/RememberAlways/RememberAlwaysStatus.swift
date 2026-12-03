//
//  RememberAlwaysStatus.swift
//  BelloHub
//

import SwiftUI

/// What the last tap on "Always remember" did: kept, with Undo and See, or not kept, with Try again; or that the visit
/// could not be read. Shared by the Saved step's card and the list.
struct RememberAlwaysStatus: View {
    @Bindable var viewModel: RememberAlwaysViewModel
    let firstName: String
    /// Opens About; nil where it cannot.
    var onSee: (() -> Void)?
    /// The sheet that writes says its own failure.
    var hidesFailure = false

    @Environment(\.locale) private var locale

    var body: some View {
        if viewModel.loadFailed {
            line {
                StatusLine(text: Text("rememberAlways.unreadable"), icon: .alert, tone: .attention)
                    .frame(minHeight: Spacing.touchTarget)
                    .accessibilityIdentifier("rememberAlways.unreadable")
                Button { viewModel.reload() } label: { Text("clientProfile.error.retry") }
                    .buttonStyle(.belloLink)
                    .accessibilityIdentifier("rememberAlways.reload")
            }
        } else if viewModel.failed != nil, !hidesFailure {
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
            done
        }
    }

    private var done: some View {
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

    /// What happened and what she can do about it, on one line while they fit (10R, 10U).
    private func line(@ViewBuilder _ content: () -> some View) -> some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: 0, wrapsLongChildren: true) { content() }
    }
}
