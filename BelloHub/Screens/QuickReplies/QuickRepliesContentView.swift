//
//  QuickRepliesContentView.swift
//  BelloHub
//

import SwiftUI

/// The list of her quick replies: tap one to read, edit or put back its message; "New reply" adds one of her own, and
/// a reply of her own is deleted from its sheet or by a swipe (asked first, `quickReplyDeletionDialog`). A native
/// `List`, with the loading, error and save-error states the other lists have.
struct QuickRepliesContentView: View {
    @State private var viewModel: QuickRepliesViewModel
    @State private var editor: QuickReplyEditorMode?
    @State private var pendingDeletion: QuickReply?
    @Environment(\.locale) private var locale

    init(service: BookingSetupService, profile: ProfessionalProfile?, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: QuickRepliesViewModel(service: service, profile: profile, toasts: toasts))
    }

    private var rowInsets: EdgeInsets {
        EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md)
    }

    /// A problem the list shows; the failed save first, since it is about what she just did.
    private enum Notice: Identifiable {
        case save(String)
        case load(String)

        var id: String {
            switch self {
            case .save: "save"
            case .load: "load"
            }
        }
    }

    private var notices: [Notice] {
        [viewModel.saveErrorMessage.map(Notice.save), viewModel.errorMessage.map(Notice.load)].compactMap { $0 }
    }

    private var noteText: String { LocalizedStringResource("quickReplies.note").resolved(in: locale) }

    @ViewBuilder
    private func notice(_ notice: Notice) -> some View {
        switch notice {
        case .save(let message):
            ErrorNotice(message: message, actionTitle: "bookingSetup.dismiss", action: viewModel.dismissSaveError)
                .accessibilityIdentifier("quickReplies.saveError")
        case .load(let message):
            ErrorNotice(message: message, actionTitle: "bookingSetup.retry", action: viewModel.load)
                .accessibilityIdentifier("quickReplies.error")
        }
    }

    var body: some View {
        List {
            Section {
                ScreenIntro("quickReplies.subtitle")
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    // A little inset: at none the first letter of a wrapped line is clipped by the list's edge.
                    .listRowInsets(EdgeInsets(top: 0, leading: Spacing.sm, bottom: Spacing.sm, trailing: Spacing.sm))
                if !notices.isEmpty {
                    // One problem at a time (D125): the failed save first, then the list that did not load.
                    NoticeStack(notices: notices, identifier: "quickReplies.notices") { notice($0) }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
            }
            Section {
                if viewModel.showsSkeleton {
                    ForEach(0..<4, id: \.self) { _ in Skeleton(height: 44).listRowBackground(Palette.surface) }
                }
                ForEach(viewModel.replies) { reply in
                    Button { editor = .edit(reply) } label: { QuickReplyRow(reply: reply) }
                        .buttonStyle(.belloRow)
                        .listRowBackground(Palette.surface)
                        .listRowInsets(rowInsets)
                        .accessibilityHint(Text("quickReplies.row.hint"))
                        .accessibilityIdentifier("quickReplies.row.\(reply.id.uuidString)")
                        .confirmationRow(reply.id)
                        // D363: Edit on every reply; Delete only on her own (a built-in one goes back to the original
                        // in its sheet). The swipe's twins are in the long-press menu (AX-M).
                        .swipeRowActions(actions(for: reply))
                }
            } header: {
                SectionHeader("quickReplies.section.yours", placement: .inline)
            }
            Section {
                // "Words like {name}": the same word she reads in her messages, in her language.
                FooterNote(Text(verbatim: QuickReplyWords.shown(noteText, in: locale)), icon: .info)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .screenMist()
        .navigationTitle(Text("quickReplies.title"))
        .navigationBarTitleDisplayMode(.inline)
        // Add in the corner, one word (R4); only once the list is read, so a new reply cannot hide a failed load.
        .toolbar {
            if viewModel.hasLoaded, viewModel.errorMessage == nil {
                ToolbarItem(placement: .topBarTrailing) {
                    AddMenu.single(identifier: "quickReplies.newButton") { editor = .add }
                }
            }
        }
        .refreshable { await viewModel.loadAsync() }
        .task { await viewModel.loadAsync() }
        .belloSheet(item: $editor) { mode in
            QuickReplyEditorSheet(mode: mode, viewModel: viewModel, locale: locale)
        }
        .quickReplyDeletionDialog($pendingDeletion, anchor: .row) { reply in Task { await viewModel.delete(reply) } }
    }

    private func actions(for reply: QuickReply) -> SwipeRowActions {
        var actions = SwipeRowActions(
            edit: .init(identifier: "quickReplies.editAction.\(reply.id.uuidString)") { editor = .edit(reply) }
        )
        if reply.builtIn == nil {
            actions.delete = .init(
                title: Text("quickReplies.editor.delete"),
                identifier: "quickReplies.deleteAction.\(reply.id.uuidString)"
            ) { pendingDeletion = reply }
        }
        return actions
    }
}

#Preview {
    NavigationStack {
        QuickRepliesContentView(service: BookingSetupService(vault: VaultService(repository: nil)), profile: nil)
    }
}
