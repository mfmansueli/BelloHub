//
//  FormBuilderNotices.swift
//  BelloHub
//

import SwiftUI

/// What she should know before she changes or saves: the plan ended, where she goes back to, what saving does to a form
/// already sent, or that the draft could not be kept.
struct FormBuilderNotices: View {
    let viewModel: FormBuilderViewModel
    @Environment(\.locale) private var locale

    /// Nothing to say takes no place in the page.
    private var isShown: Bool {
        viewModel.isReadOnly || viewModel.autosave == .failed || viewModel.returnsTo != nil || viewModel.createsVersion
            || !viewModel.formIssues.isEmpty
    }

    var body: some View {
        if isShown {
            VStack(alignment: .leading, spacing: Spacing.row) { notices }
        }
    }

    @ViewBuilder
    private var notices: some View {
        if viewModel.isReadOnly {
            StatusLine(text: Text("formBuilder.readOnly.note"), icon: .lock)
                .accessibilityIdentifier("formBuilder.readOnly")
        }
        if viewModel.autosave == .failed {
            ErrorNotice(
                message: LocalizedStringResource("formBuilder.draft.failed.message").resolved(in: locale),
                actionTitle: "formSend.tryAgain", action: viewModel.retryKeep
            )
            .accessibilityIdentifier("formBuilder.draftFailed")
        }
        if let client = viewModel.returnsTo {
            let name = BidiIsolate.wrap(client)
            InlineNotice(
                style: .info, title: Text("formBuilder.returns.title"),
                message: Text(LocalizedStringResource(
                    "formBuilder.returns.message", defaultValue: "Sending to \(name) is still open."
                )),
                icon: .user
            )
            .accessibilityIdentifier("formBuilder.returns")
        }
        if viewModel.createsVersion { nextVersion }
        ForEach(viewModel.formIssues, id: \.self) { issue in
            if let words = FormsWording.formIssue(issue) {
                InlineNotice(style: .warning, title: Text(words), icon: .alert)
                    .accessibilityIdentifier("formBuilder.formIssue")
            }
        }
    }

    private var nextVersion: some View {
        let next = viewModel.nextVersion
        return InlineNotice(
            style: .info,
            title: Text(LocalizedStringResource(
                "formBuilder.newVersion.title", defaultValue: "Saving makes version \(next)"
            )),
            message: Text(verbatim: nextVersionDetail), icon: .note
        )
        .accessibilityIdentifier("formBuilder.newVersion")
    }

    /// Two sentences with a count each, so the plurals never depend on one another. An unknown count says no number.
    private var nextVersionDetail: String {
        var lines: [LocalizedStringResource] = []
        if let count = viewModel.responseCount {
            if count > 0 {
                lines.append(LocalizedStringResource(
                    "formBuilder.newVersion.answers", defaultValue: "The \(count) answers received don't change."
                ))
            }
        } else {
            lines.append(LocalizedStringResource("formBuilder.newVersion.answersUnknown"))
        }
        let open = viewModel.openLinkCount
        if open > 0 {
            lines.append(LocalizedStringResource(
                "formBuilder.newVersion.links",
                defaultValue: "The \(open) open links keep the version they were sent with."
            ))
        }
        if lines.isEmpty { lines.append(LocalizedStringResource("formBuilder.newVersion.none")) }
        return lines.map { $0.resolved(in: locale) }.joined(separator: " ")
    }
}
