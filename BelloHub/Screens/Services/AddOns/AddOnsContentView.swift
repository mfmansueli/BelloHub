//
//  AddOnsContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 6.3: a native `List`, where each add-on has its own switch, tapping it opens the form, swiping
/// deletes it and Edit reorders. Under it, the card that shows clients' side of the same list.
struct AddOnsContentView: View {
    @State private var viewModel: AddOnsViewModel
    @State private var editor: AddOnEditorMode?
    @State private var pendingDeletion: AddOn?
    @Environment(\.locale) private var locale
    private let profile: ProfileService

    init(
        repository: (any CatalogRepository)?, profile: ProfileService, locale: Locale, toasts: ToastService? = nil
    ) {
        self.profile = profile
        _viewModel = State(initialValue: AddOnsViewModel(repository: repository, locale: locale, toasts: toasts))
    }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("addOns.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.addOns.count > 1 {
                    ToolbarItem(placement: .topBarTrailing) {
                        EditButton().accessibilityIdentifier("addOns.editButton")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button { editor = .add } label: { Image(icon: .plus) }
                        .accessibilityLabel(Text("addOns.new"))
                        // Voice Control: the name as VoiceOver says it, then the short word she is likely to say (P4).
                        .accessibilityInputLabels([Text("addOns.new"), Text("voiceControl.add")])
                        .accessibilityIdentifier("addOns.addButton")
                }
            }
            .task { await viewModel.loadAsync() }
            .belloSheet(item: $editor) { mode in
                AddOnEditorSheet(mode: mode, viewModel: viewModel, formatters: formatters)
            }
            .addOnDeletionDialog(
                $pendingDeletion, anchor: .row, identifier: "addOns.deleteConfirmButton",
                onConfirm: { addOn in Task { await viewModel.delete(addOn) } }
            )
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.showsEmptyState {
            EmptyState(
                icon: .sparkle, title: "addOns.empty.title", message: "addOns.empty.message",
                actions: [.primary(Text("addOns.new"), id: "addOns.empty.addButton") { editor = .add }]
            )
            .accessibilityIdentifier("addOns.empty")
            .centeredOnScreen()
        } else {
            list
        }
    }

    private var list: some View {
        List {
            Section {
                ScreenIntro("addOns.subtitle")
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 0, leading: Spacing.sm, bottom: Spacing.sm, trailing: Spacing.sm))
            }
            notices
            addOnsSection
            Section {
                FooterNote(text: "addOns.footer", icon: .info)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
            Section {
                AddOnsPreviewCard(offered: viewModel.offered, formatters: formatters)
                    .accessibilityIdentifier("addOns.preview")
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .refreshable { await viewModel.loadAsync() }
    }

    /// One slot, the most serious first (D125): the others fold into the stack's "N notices" line.
    @ViewBuilder
    private var notices: some View {
        let ordered = AddOnsNotices.ordered(
            hasSaveError: viewModel.saveErrorMessage != nil, hasLoadError: viewModel.errorMessage != nil,
            leavesAddOnsOut: viewModel.leavesAddOnsOut
        )
        if !ordered.isEmpty {
            Section {
                NoticeStack(notices: ordered, identifier: "addOns.notices") { notice in
                    noticeRow(notice)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
        }
    }

    @ViewBuilder
    private func noticeRow(_ notice: AddOnsNotice) -> some View {
        switch notice {
        case .saveError:
            if let message = viewModel.saveErrorMessage {
                ErrorNotice(message: message, actionTitle: "addOns.dismiss", action: viewModel.dismissSaveError)
                    .accessibilityIdentifier("addOns.saveError")
            }
        case .loadError:
            if let message = viewModel.errorMessage {
                ErrorNotice(message: message, actionTitle: "addOns.retry", action: viewModel.load)
                    .accessibilityIdentifier("addOns.error")
            }
        case .pageLimit:
            StatusLine(
                text: Text(spoken: LocalizedStringResource(
                    "addOns.limitNotice",
                    defaultValue: """
                    Your page offers only the first \(PublishPayloads.addOnsLimit). \
                    Drag the ones you want to the top.
                    """
                ), locale: locale),
                icon: .info
            )
            .accessibilityIdentifier("addOns.limitNotice")
        }
    }

    private var addOnsSection: some View {
        Section {
            if viewModel.showsSkeleton {
                ForEach(0..<3, id: \.self) { _ in Skeleton(height: 56).listRowBackground(Palette.surface) }
            }
            ForEach(Array(viewModel.addOns.enumerated()), id: \.element.id) { index, addOn in
                AddOnRow(
                    addOn: addOn, formatters: formatters, onEdit: { editor = .edit(addOn) },
                    onToggle: { viewModel.setOffered($0, for: addOn) }
                )
                .confirmationRow(addOn.id)
                .listRowBackground(Palette.surface)
                .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
                .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteAction(addOn) }
                // The swipe's twin and Move up / down in the long-press menu: no swipe or drag needed (AX-M).
                .reorderActions(
                    index: index, count: viewModel.addOns.count, move: { viewModel.move(from: $0, to: $1) },
                    rowActions: { deleteAction(addOn, place: .menu) }
                )
            }
            .onMove { source, destination in viewModel.move(from: source, to: destination) }
            .onDelete { offsets in pendingDeletion = offsets.first.map { viewModel.addOns[$0] } }
            if viewModel.hasLoaded { newRow }
        }
    }

    private func deleteAction(_ addOn: AddOn, place: SwipeDeleteButton.Place = .swipe) -> some View {
        SwipeDeleteButton(
            title: Text("addOns.delete.action"), place: place, identifier: "addOns.deleteAction.\(addOn.id.uuidString)"
        ) { pendingDeletion = addOn }
    }

    private var newRow: some View {
        Button { editor = .add } label: {
            AddRowLabel(title: "addOns.new")
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        .accessibilityIdentifier("addOns.newButton")
    }

    private var formatters: Formatters {
        let zone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: zone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }
}
