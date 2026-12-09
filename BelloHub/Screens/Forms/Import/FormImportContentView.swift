//
//  FormImportContentView.swift
//  BelloHub
//

import SwiftUI

/// The import's first screen (F3b): what she picked behind the door is read at once, with a bar at the bottom that says
/// which page and how far, then how far Apple Intelligence has checked, with Stop (C10); then the review is pushed in
/// the same stack (F3c), or a consent goes to its editor (F5c). The list of sources shows only when there is nothing
/// to read: opened without a pick, after Stop, or after a read that failed, which says why so she can try another way
/// (a Word file that cannot be read offers the scan).
struct FormImportContentView: View {
    @State private var viewModel: FormImportViewModel
    @State private var start: FormImportStart?
    @State private var hasStarted = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(ToastService.self) private var toasts: ToastService?

    private let pick: Result<FormImportSource, FormTextReadError>?
    private let canScan: Bool
    private let onSaved: (FormImportSaved) -> Void
    private let onConsent: ((FormReadText) -> Void)?

    init(
        viewModel: FormImportViewModel, pick: Result<FormImportSource, FormTextReadError>? = nil,
        canScan: Bool = FormImportSourcePicker.canScan(),
        onSaved: @escaping (FormImportSaved) -> Void, onConsent: ((FormReadText) -> Void)?
    ) {
        _viewModel = State(initialValue: viewModel)
        self.pick = pick
        self.canScan = canScan
        self.onSaved = onSaved
        self.onConsent = onConsent
    }

    private var isWorking: Bool { viewModel.isReading || viewModel.isBuilding }

    /// The list of sources: not while a pick is read, nor before it starts.
    private var showsSources: Bool { !isWorking && (pick == nil || hasStarted) }

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    ScreenIntro("formImport.source.intro")
                        .accessibilityIdentifier("formImport.intro")
                    if showsSources {
                        SectionHeader("formImport.source.title")
                        sources
                    }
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
            .safeAreaInset(edge: .bottom, spacing: 0) { if isWorking { workingBar } }
            .navigationDestination(for: FormImportRoute.self) { _ in review }
        }
        .formImportSourcePicker(start: $start, onPick: viewModel.start)
        .task {
            guard !hasStarted, let pick else { return }
            hasStarted = true
            viewModel.start(pick)
        }
        .onChange(of: viewModel.saved) { _, saved in
            guard let saved else { return }
            toasts?.announce(Self.savedText(saved).resolved(in: locale), haptic: true)
            onSaved(saved)
            dismiss()
        }
        .onChange(of: viewModel.consentRead) { _, read in
            guard let read else { return }
            onConsent?(read)
            dismiss()
        }
    }

    // MARK: - Sources

    private var sources: some View {
        ListCard(dividerInset: Spacing.md) {
            if canScan {
                source(.scan, title: "formImport.source.scan",
                       detail: "formImport.source.scan.detail", identifier: "formImport.source.scan")
            }
            source(.photos, title: "formImport.source.photo",
                   detail: "formImport.source.photo.detail", identifier: "formImport.source.photo")
            source(.files, title: "formImport.source.file",
                   detail: "formImport.source.file.detail", identifier: "formImport.source.file")
        }
    }

    private func source(
        _ start: FormImportStart, title: LocalizedStringKey, detail: LocalizedStringKey, identifier: String
    ) -> some View {
        Button { self.start = start } label: {
            SettingsRow(
                icon: start == .files ? .document : start == .scan ? .scan : .image,
                area: start == .files ? .agenda : .clients, title: Text(title), subtitle: Text(detail)
            )
        }
        .buttonStyle(RowPressStyle())
        .accessibilityIdentifier(identifier)
    }

    private func errorNotice(_ error: FormTextReadError) -> some View {
        InlineNotice(style: .warning, title: Text(FormImportWording.error(error)))
            .accessibilityIdentifier("formImport.error")
    }

    /// The bar at the bottom while it works (C10, D212): the page it reads, then the share Apple Intelligence has
    /// checked, right above the screen's one button, Stop. Before the first page is counted it says it is reading.
    private var workingBar: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                TaskProgressBar(
                    label: progress.map { Text(FormImportWording.progress($0)) } ?? Text("formImport.reading"),
                    fraction: progress?.fraction ?? 0,
                    identifier: "formImport.reading"
                )
                Button(action: viewModel.cancelReading) { Text("formImport.progress.stop") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("formImport.reading.stop")
            }
        }
    }

    private var progress: FormImportProgress? { viewModel.buildProgress ?? viewModel.readProgress }

    @ToolbarContentBuilder
    private var closeButton: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { dismiss() }
                .accessibilityIdentifier("formImport.closeButton")
        }
    }

    // MARK: - Review

    /// The review is the editor (F3c): her health form's match, or her questions, as the Tipo picker says. It closes
    /// the sheet rather than going back to the read: there is nothing to do there once it is read.
    private var review: some View {
        Group {
            if viewModel.kind == .health {
                FormImportHealthReviewView(viewModel: viewModel)
            } else {
                FormImportReviewView(viewModel: viewModel)
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .close) { dismiss() }
                    .accessibilityIdentifier("formImport.review.close")
            }
        }
    }

    private static func savedText(_ saved: FormImportSaved) -> LocalizedStringResource {
        switch saved {
        case .form: LocalizedStringResource("formImport.saved.form")
        case .health: LocalizedStringResource("formImport.saved.health")
        }
    }
}
