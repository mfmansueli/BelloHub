//
//  PhotoPostContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of the post editor: the post, its templates, the format, what to hide, the dates and the signature, the
/// permission box, and Save and Share pinned under it all. It scrolls at every text size, so nothing is ever cut.
struct PhotoPostContentView: View {
    @State private var viewModel: PhotoPostViewModel
    /// True while her finger draws, so the page does not scroll under it.
    @State private var isDrawing = false
    @State private var addsHandle = false
    private let onSaved: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        request: PhotoPostRequest, vault: VaultService, profile: ProfileService, tools: PhotoPostTools,
        toasts: ToastService, onSaved: @escaping () -> Void = {}
    ) {
        self.onSaved = onSaved
        _viewModel = State(initialValue: PhotoPostViewModel(
            request: request, vault: vault, profile: profile, tools: tools, toasts: toasts
        ))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                ScreenStateView(phase: viewModel.phase, prefix: "photoPost", rows: 2, retry: viewModel.load) {
                    EmptyState(
                        icon: .image, title: "photoPost.empty.title", message: "photoPost.empty.message"
                    )
                    .accessibilityIdentifier("photoPost.empty")
                } content: {
                    editor
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDisabled(isDrawing)
            .background(Palette.bg)
            .navigationTitle(Text("photoPost.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("photoPost.closeButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if viewModel.phase == .content {
                    PhotoPostShareBar(items: viewModel.shareItems(in: locale), isSaving: viewModel.isSaving) {
                        viewModel.save(in: locale)
                    }
                }
            }
        }
        .accessibilityIdentifier("photoPost")
        .belloSheet(isPresented: $addsHandle) { PhotoPostHandleSheet(viewModel: viewModel) }
        .task { await viewModel.loadAsync() }
        .onChange(of: viewModel.didSave) { _, saved in if saved { onSaved() } }
    }

    // MARK: - Sections

    private var editor: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            PhotoPostPreview(
                pages: (0..<viewModel.pageCount).map { viewModel.page($0, in: locale) },
                format: viewModel.format, isBrushOn: viewModel.hiding == .brush, isDrawing: $isDrawing,
                onStroke: viewModel.add
            )
            .frame(maxWidth: .infinity)
            if viewModel.isMissingPhotos {
                StatusLine(text: Text("photoPost.partial"), icon: .alert, tone: .attention)
                    .accessibilityIdentifier("photoPost.partial")
            }
            if viewModel.hiding == .brush {
                PhotoPostBrushBar(
                    canUndo: viewModel.canUndoStroke, undo: viewModel.undoStroke, clear: viewModel.clearStrokes
                )
            }
            PostTemplateStrip(
                templates: viewModel.templates, photoCount: viewModel.photos.count, selected: viewModel.template,
                choose: viewModel.choose
            )
            SegmentedChoiceRow(
                title: "photoPost.format", selection: $viewModel.format, options: PostFormat.allCases,
                label: { $0.title.resolved(in: locale) }, identifier: "photoPost.format", titleStyle: .menuOnly
            )
            hideFace
            PhotoPostSignatureCard(
                hasHandle: viewModel.handle != nil, showsDates: $viewModel.showsDates,
                showsName: $viewModel.showsName, showsHandle: $viewModel.showsHandle,
                showsMark: $viewModel.showsMark, addHandle: viewModel.canAddHandle ? { addsHandle = true } : nil
            )
            PhotoPermissionRow(
                isOn: Binding(get: { viewModel.hasPermission }, set: viewModel.setPermission),
                identifier: "photoPost.permission"
            )
        }
    }

    private var hideFace: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SegmentedChoiceRow(
                title: "photoPost.hide",
                selection: Binding(get: { viewModel.hiding }, set: viewModel.choose), options: FaceHiding.allCases,
                label: { $0.title.resolved(in: locale) }, identifier: "photoPost.hide"
            )
            if viewModel.hiding.needsFace, viewModel.isSearchingFaces {
                StatusLine(text: Text("photoPost.hide.searching"), isBusy: true)
                    .accessibilityIdentifier("photoPost.hide.searching")
            }
            switch viewModel.faceNotice {
            case .notFound:
                StatusLine(text: Text("photoPost.hide.notFound"), icon: .alert, tone: .attention)
                    .accessibilityIdentifier("photoPost.hide.notFound")
            case .someNotFound:
                StatusLine(text: Text("photoPost.hide.someNotFound"), icon: .alert, tone: .attention)
                    .accessibilityIdentifier("photoPost.hide.someNotFound")
            case nil:
                EmptyView()
            }
        }
    }
}
