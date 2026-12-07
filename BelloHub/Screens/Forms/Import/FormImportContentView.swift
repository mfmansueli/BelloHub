//
//  FormImportContentView.swift
//  BelloHub
//

import PhotosUI
import SwiftUI

/// The import's first screen, "Where from?": scan the paper, a photo from her library, or a file (PDF or Word).
/// While it reads, a bar at the bottom says which page and how far, with Stop (C10); then "What is it?" and the
/// review are pushed in the same stack. A read that fails says why and stays here, so she can try another way (a Word
/// file that cannot be read offers the scan).
struct FormImportContentView: View {
    @State private var viewModel: FormImportViewModel
    @State private var isScanning = false
    @State private var isImportingFile = false
    @State private var pickedPhoto: PhotosPickerItem?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(ToastService.self) private var toasts: ToastService?

    private let scanner: any DocumentScanning
    private let onSaved: (FormImportSaved) -> Void
    private let onConsent: ((FormReadText) -> Void)?

    init(
        viewModel: FormImportViewModel, scanner: any DocumentScanning = VisionDocumentScanning.make(),
        onSaved: @escaping (FormImportSaved) -> Void, onConsent: ((FormReadText) -> Void)?
    ) {
        _viewModel = State(initialValue: viewModel)
        self.scanner = scanner
        self.onSaved = onSaved
        self.onConsent = onConsent
    }

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    ScreenIntro("formImport.source.intro")
                        .accessibilityIdentifier("formImport.intro")
                    SectionHeader("formImport.source.title")
                    sources
                    if let error = viewModel.readError { errorNotice(error) }
                    FooterNote(text: "formImport.privacy")
                        .accessibilityIdentifier("formImport.privacy")
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.sm)
            }
            .background(Palette.bg)
            .navigationTitle(Text("formImport.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { closeButton }
            .safeAreaInset(edge: .bottom, spacing: 0) { if viewModel.isReading { readingState } }
            .navigationDestination(for: FormImportRoute.self) { route in
                destination(route)
            }
        }
        .systemFullScreenCover(isPresented: $isScanning) {
            DocumentScannerSheet { pages in
                isScanning = false
                if let pages { viewModel.read(.images(pages)) }
            }
            .ignoresSafeArea()
        }
        .fileImporter(
            isPresented: $isImportingFile, allowedContentTypes: viewModel.reader.allowedContentTypes
        ) { outcome in
            switch outcome {
            case .success(let url): viewModel.read(.file(url))
            case .failure: viewModel.failReading(.unreadable)
            }
        }
        .onChange(of: pickedPhoto) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
        .onChange(of: viewModel.saved) { _, saved in
            guard let saved else { return }
            toasts?.announce(Self.savedText(saved).resolved(in: locale), haptic: true)
            onSaved(saved)
            dismiss()
        }
    }

    // MARK: - Sources

    private var sources: some View {
        ListCard(dividerInset: Spacing.md) {
            Button(action: scan) {
                SettingsRow(icon: .scan, area: .clients, title: Text("formImport.source.scan"),
                            subtitle: Text("formImport.source.scan.detail"))
            }
            .buttonStyle(RowPressStyle())
            .accessibilityIdentifier("formImport.source.scan")
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                SettingsRow(icon: .image, area: .clients, title: Text("formImport.source.photo"),
                            subtitle: Text("formImport.source.photo.detail"))
            }
            .buttonStyle(RowPressStyle())
            .accessibilityIdentifier("formImport.source.photo")
            Button(action: chooseFile) {
                SettingsRow(icon: .document, area: .agenda, title: Text("formImport.source.file"),
                            subtitle: Text("formImport.source.file.detail"))
            }
            .buttonStyle(RowPressStyle())
            .accessibilityIdentifier("formImport.source.file")
        }
        .disabled(viewModel.isReading)
    }

    private func errorNotice(_ error: FormTextReadError) -> some View {
        InlineNotice(style: .warning, title: Text(FormImportWording.error(error)))
            .accessibilityIdentifier("formImport.error")
    }

    /// The read's bottom bar (C10): the page it is on and the share done, right above the screen's one button, Stop;
    /// before the first page is counted it says it is reading, at 0%.
    private var readingState: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                TaskProgressBar(
                    label: viewModel.readProgress.map { Text(FormImportWording.progress($0)) }
                        ?? Text("formImport.reading"),
                    fraction: viewModel.readProgress?.fraction ?? 0,
                    identifier: "formImport.reading"
                )
                Button(action: viewModel.cancelReading) { Text("formImport.progress.stop") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("formImport.reading.stop")
            }
        }
    }

    @ToolbarContentBuilder
    private var closeButton: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { dismiss() }
                .accessibilityIdentifier("formImport.closeButton")
        }
    }

    // MARK: - Destinations

    @ViewBuilder
    private func destination(_ route: FormImportRoute) -> some View {
        switch route {
        case .kind:
            FormImportKindView(viewModel: viewModel) { read in
                onConsent?(read)
                dismiss()
            }
        case .questions:
            FormImportReviewView(viewModel: viewModel)
        case .health:
            FormImportHealthReviewView(viewModel: viewModel)
        }
    }

    // MARK: - Private

    private func scan() {
        #if DEBUG
        if LaunchOptions.current.formImport.fixture != nil {
            viewModel.read(.images([]))
            return
        }
        #endif
        if scanner.answersAtOnce {
            viewModel.read(.images(scanner.scriptedPages()))
        } else if scanner.isAvailable {
            isScanning = true
        } else {
            // A simulator or an iPhone without the document camera: the library and the files still work.
            viewModel.failReading(.unreadable)
        }
    }

    private func chooseFile() {
        #if DEBUG
        if LaunchOptions.current.formImport.fixture != nil {
            viewModel.read(.images([]))
            return
        }
        #endif
        isImportingFile = true
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { pickedPhoto = nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            viewModel.failReading(.unreadable)
            return
        }
        await viewModel.readAsync(.images([data]))
    }

    private static func savedText(_ saved: FormImportSaved) -> LocalizedStringResource {
        switch saved {
        case .form: LocalizedStringResource("formImport.saved.form")
        case .health: LocalizedStringResource("formImport.saved.health")
        }
    }
}
