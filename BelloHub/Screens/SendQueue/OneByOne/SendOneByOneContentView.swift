//
//  SendOneByOneContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of "Send one by one" (canvas board "Enviar uma por uma"): "1 of 5", the client, the message as she will
/// send it (she can edit it), "Another way: SMS, call or copy", then the one primary button that opens WhatsApp (or
/// Messages), "Later" (in 1 hour, tonight, tomorrow) and "Don't send" (with "Never send this to this client" in its
/// menu).
/// The next message is ready when she comes back from the chat.
struct SendOneByOneContentView: View {
    @State private var viewModel: SendOneByOneViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @FocusState private var editorFocused: Bool

    init(viewModel: SendOneByOneViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if let item = viewModel.current {
                    message(item)
                } else {
                    finished
                }
            }
            .background(Palette.bg)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("sendQueue.oneByOne.close")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        .task { await viewModel.prepare() }
        .presentationDetents([.large])
    }

    private var title: Text {
        guard viewModel.current != nil else { return Text(LocalizedStringResource("sendQueue.title")) }
        let position = viewModel.position
        let total = viewModel.items.count
        return Text(LocalizedStringResource("sendQueue.oneByOne.progress", defaultValue: "\(position) of \(total)"))
    }

    // MARK: - One message

    private func message(_ item: SendQueueItem) -> some View {
        let formatters = viewModel.business.formatters(displayLocale: locale)
        let wording = SendQueueWording(formatters: formatters, now: viewModel.now())
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                PersonRow(name: item.client.name, person: .client(item.client.id), titleIsHeader: true) {
                    Text(spoken: wording.line(item), locale: locale)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("sendQueue.oneByOne.client")
                bubble
                otherWay
                if let text = viewModel.shareText { shareFallback(text) }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    @ViewBuilder
    private var bubble: some View {
        if viewModel.isEditing {
            TextEditor(text: $viewModel.draft)
                .font(Typography.callout)
                .frame(minHeight: 160)
                .padding(Spacing.sm)
                .fieldBorder(focused: editorFocused)
                .focused($editorFocused)
                .accessibilityLabel(Text(LocalizedStringResource("sendQueue.oneByOne.editText")))
                .accessibilityIdentifier("sendQueue.oneByOne.editor")
        } else {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                MessageBubble {
                    if viewModel.isPreparing && viewModel.draft.isEmpty {
                        ProgressView().frame(maxWidth: .infinity)
                    } else {
                        Text(verbatim: viewModel.draft).font(Typography.callout)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityIdentifier("sendQueue.oneByOne.message")
                Button {
                    viewModel.isEditing = true
                    editorFocused = true
                } label: {
                    Text(LocalizedStringResource("sendQueue.oneByOne.editText", defaultValue: "Edit the text"))
                }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("sendQueue.oneByOne.edit")
            }
        }
    }

    /// SMS, call or copy, in one native menu.
    private var otherWay: some View {
        Menu {
            Button(action: viewModel.sendBySMS) {
                Label { Text(LocalizedStringResource("sendQueue.oneByOne.sms", defaultValue: "Send by SMS")) }
                    icon: { Image(icon: .chat) }
            }
            .accessibilityIdentifier("sendQueue.oneByOne.sms")
            Button(action: viewModel.call) {
                Label { Text(LocalizedStringResource("sendQueue.oneByOne.call", defaultValue: "Call")) }
                    icon: { Image(icon: .phone) }
            }
            .accessibilityIdentifier("sendQueue.oneByOne.call")
            Button(action: viewModel.copy) {
                Label { Text(LocalizedStringResource("sendQueue.oneByOne.copy", defaultValue: "Copy the text")) }
                    icon: { Image(icon: .copy) }
            }
            .accessibilityIdentifier("sendQueue.oneByOne.copy")
        } label: {
            Text(LocalizedStringResource(
                "sendQueue.oneByOne.otherWay", defaultValue: "Another way: SMS, call or copy"
            ))
            .frame(minHeight: Spacing.touchTarget)
        }
        .buttonStyle(.belloLink)
        .disabled(viewModel.isWorking)
        .accessibilityIdentifier("sendQueue.oneByOne.otherWay")
    }

    private func shareFallback(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ShareFallbackCard(text: text, identifier: "sendQueue.oneByOne")
            Button(action: viewModel.shareFinished) {
                Text(LocalizedStringResource("sendQueue.oneByOne.next", defaultValue: "Next message"))
            }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier("sendQueue.oneByOne.next")
        }
    }

    // MARK: - Actions

    private var actions: some View {
        VStack(spacing: Spacing.sm) {
            Button(action: viewModel.send) {
                Text(viewModel.channel == .whatsapp
                    ? LocalizedStringResource("sendQueue.oneByOne.openWhatsApp", defaultValue: "Open in WhatsApp")
                    : LocalizedStringResource("sendQueue.oneByOne.sms"))
            }
            .buttonStyle(.belloPrimary)
            .buttonLoading(viewModel.isWorking)
            .disabled(!viewModel.canSend)
            .accessibilityIdentifier("sendQueue.oneByOne.open")
            HStack(spacing: Spacing.sm) {
                laterMenu
                dontSendMenu
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }

    private var laterMenu: some View {
        Menu {
            ForEach(viewModel.laterOptions()) { option in
                Button { viewModel.later(option) } label: { Text(option.label) }
                    .accessibilityIdentifier("sendQueue.later.\(option.rawValue)")
            }
        } label: {
            Text(LocalizedStringResource("sendQueue.oneByOne.later", defaultValue: "Later"))
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier("sendQueue.later")
    }

    /// A tap is "Don't send"; the menu also has "Don't send this to her again".
    private var dontSendMenu: some View {
        Menu {
            Button(role: .destructive, action: viewModel.neverAgain) {
                Text(LocalizedStringResource(
                    "sendQueue.oneByOne.neverAgain", defaultValue: "Never send this to this client"
                ))
            }
            .accessibilityIdentifier("sendQueue.neverAgain")
        } label: {
            Text(LocalizedStringResource("sendQueue.oneByOne.dontSend", defaultValue: "Don't send"))
                .frame(maxWidth: .infinity)
        } primaryAction: {
            viewModel.dontSend()
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier("sendQueue.dontSend")
    }

    // MARK: - Done

    private var finished: some View {
        EmptyState(
            icon: .check,
            title: Text(LocalizedStringResource("sendQueue.oneByOne.done.title", defaultValue: "All done for now")),
            message: Text(LocalizedStringResource(
                "sendQueue.oneByOne.done.message", defaultValue: "Nothing else to send right now."
            )),
            actions: [.primary(Text("common.close"), id: "sendQueue.oneByOne.doneButton", action: { dismiss() })]
        )
        .accessibilityIdentifier("sendQueue.oneByOne.done")
        .centeredOnScreen()
    }
}
