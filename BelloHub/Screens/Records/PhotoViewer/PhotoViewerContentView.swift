//
//  PhotoViewerContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of the photo viewer (CLI-09, WORK-11), which owns the ViewModel: her client's photos one at a time, swiped
/// sideways, pinched or double-tapped to zoom; the day, the kind and who can see it, which she can change; the
/// permission box (D143l); and Share for any photo (D143m), through the share sheet, never the camera roll.
struct PhotoViewerContentView: View {
    @State private var viewModel: PhotoViewerViewModel
    @Environment(ProfileService.self) private var profile
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        request: PhotoViewerRequest, vault: VaultService, permission: any PostPermissionStoring, toasts: ToastService
    ) {
        _viewModel = State(initialValue: PhotoViewerViewModel(
            request: request, vault: vault, permission: permission, toasts: toasts
        ))
    }

    private var formatters: Formatters {
        let timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(Text(title))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("photoViewer.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                    if let photo = viewModel.current {
                        ToolbarItem(placement: .primaryAction) {
                            Button { viewModel.share(photo) } label: {
                                Label { Text("photoViewer.share") } icon: { Image(icon: .share) }
                            }
                            .accessibilityIdentifier("photoViewer.shareButton")
                        }
                    }
                }
        }
        .task { await viewModel.loadAsync() }
        .systemSheet(isPresented: sharingBinding, onDismiss: viewModel.shareFinished) {
            if let file = viewModel.sharing {
                ActivityShareSheet(url: file.url, excluded: [.saveToCameraRoll]) { _ in viewModel.shareFinished() }
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private var title: LocalizedStringResource {
        guard let position = viewModel.position, position.count > 1 else {
            return LocalizedStringResource("recordHistory.photo.title")
        }
        return LocalizedStringResource(
            "photoViewer.position", defaultValue: "\(position.index) of \(position.count)"
        ).localized(in: locale)
    }

    private var sharingBinding: Binding<Bool> {
        Binding(get: { viewModel.sharing != nil }, set: { if !$0 { viewModel.shareFinished() } })
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            RecordStateView(prefix: "photoViewer", isMissing: false, errorMessage: nil, retry: viewModel.load)
        case .empty:
            EmptyState(
                icon: .image, title: Text("recordHistory.photo.missing.title"),
                message: Text("recordHistory.photo.missing.message")
            )
            .accessibilityIdentifier("photoViewer.empty")
            .centeredOnScreen()
        case .failed:
            RecordStateView(
                prefix: "photoViewer", isMissing: false,
                errorMessage: String(interface: LocalizedStringResource("photoViewer.error.load")),
                retry: viewModel.load
            )
        case .loaded:
            pages
        }
    }

    private var pages: some View {
        VStack(spacing: 0) {
            TabView(selection: $viewModel.currentID) {
                ForEach(viewModel.photos) { photo in
                    ZoomablePhoto(photo: photo, label: photoLabel(photo), load: viewModel.imageData)
                        .photoKindActions(photo) { viewModel.setKind($0, of: photo) }
                        .tag(photo.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: viewModel.photos.count > 1 ? .automatic : .never))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .accessibilityIdentifier("photoViewer.pages")
            if let photo = viewModel.current {
                // At the largest text sizes the details scroll in their half, so the photo always keeps the other.
                ViewThatFits(in: .vertical) {
                    details(photo)
                    ScrollView { details(photo) }
                }
                .background(Palette.surface)
            }
        }
    }

    private func details(_ photo: Photo) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            // The kind is the "Type" row's own value, so the header is only the day.
            SectionHeader(title: Text(verbatim: formatters.dateTime(photo.takenAt)), placement: .inline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("photoViewer.details")
            if let message = viewModel.errorMessage {
                ErrorNotice(
                    message: message, actionTitle: "recordHistory.error.dismiss", action: viewModel.dismissError
                )
                    .accessibilityIdentifier("photoViewer.errorNotice")
            }
            // The shared menu rows (ROW-1).
            MenuRow(
                title: "treatmentFlow.photos.kind",
                selection: Binding(get: { photo.kind }, set: { viewModel.setKind($0, of: photo) }),
                value: photo.kind.title.resolved(in: locale), minHeight: Spacing.touchTarget
            ) {
                ForEach(PhotoKind.allCases) { option in
                    Text(option.title).tag(option).accessibilityIdentifier("photoKind.\(option.rawValue)")
                }
            }
            .disabled(viewModel.isWorking)
            .accessibilityIdentifier("photoViewer.kind")
            MenuRow(
                title: "recordHistory.photo.visibility",
                selection: Binding(get: { photo.visibility }, set: { viewModel.setVisibility($0, of: photo) }),
                value: photo.visibility.title.resolved(in: locale), minHeight: Spacing.touchTarget
            ) {
                ForEach(PhotoVisibility.allCases, id: \.self) { option in
                    Text(option.title).tag(option)
                }
            }
            .disabled(viewModel.isWorking)
            .accessibilityIdentifier("photoViewer.visibility")
            PhotoPermissionRow(
                isOn: Binding(get: { viewModel.hasPermission }, set: viewModel.setPermission),
                identifier: "photoViewer.permission"
            )
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
    }

    private func photoLabel(_ photo: Photo) -> Text {
        let kind = photo.kind.title.resolved(in: locale)
        return Text(spoken: LocalizedStringResource(
            "recordHistory.photo.label", defaultValue: "\(kind) photo"
        ), locale: locale)
    }
}
