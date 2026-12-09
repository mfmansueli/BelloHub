//
//  ClientModeFileRequestView.swift
//  BelloHub
//

import SwiftUI
import UniformTypeIdentifiers

/// A file request in client mode (F9d): a photo of the paper (the camera) or a file from Files (a PDF or a picture),
/// up to the number asked, each listed with Remove. They land in the client's Documents, with the answer, like the ones
/// a link brings.
struct ClientModeFileRequestView: View {
    let viewModel: ClientModeViewModel
    let question: PublicForm.Question
    @State private var showsCamera = false
    @State private var showsFiles = false
    @Environment(\.locale) private var locale

    private var limit: Int { FormRequestRules.clamped(question.file?.count ?? 1, to: FormRequestRules.fileCounts) }
    private var files: [ConsentDocument] { viewModel.answers.files[question.id] ?? [] }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            if !files.isEmpty {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(Array(files.enumerated()), id: \.offset) { index, file in row(file, index: index) }
                }
                .environment(\.isOnMist, false)
            }
            if files.count < limit {
                Button { showsCamera = true } label: {
                    Label { Text("clientMode.file.photo") } icon: { Image(icon: .camera) }
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.belloSecondary)
                .disabled(!ClientModeCapture.isAvailable || viewModel.isPreparing)
                .accessibilityIdentifier("clientMode.file.photo")
                Button { showsFiles = true } label: {
                    Label { Text("clientMode.file.choose") } icon: { Image(icon: .paperclip) }
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.belloSecondary)
                .disabled(viewModel.isPreparing)
                .accessibilityIdentifier("clientMode.file.choose")
            }
            Text(verbatim: LocalizedStringResource(
                "clientMode.file.types", defaultValue: "PDF or photo · up to \(limit)"
            ).resolved(in: locale))
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
            if viewModel.isPreparing {
                StatusLine(text: Text("clientMode.file.preparing"), icon: .document, isBusy: true)
            }
            if viewModel.itemFailed {
                StatusLine(text: Text("clientMode.item.failed"), icon: .alert, tone: .attention)
                    .accessibilityIdentifier("clientMode.item.failed")
            }
        }
        .clientModeCamera(isPresented: $showsCamera, viewModel: viewModel) { data in
            Task { await viewModel.addPaperPhoto(data, for: question) }
        }
        .fileImporter(isPresented: $showsFiles, allowedContentTypes: [.pdf, .image]) { result in
            viewModel.isCapturing = false
            guard case .success(let url) = result else { return }
            Task { await viewModel.addFile(at: url, for: question) }
        }
        .onChange(of: showsFiles) { _, shows in viewModel.isCapturing = shows }
    }

    private func row(_ file: ConsentDocument, index: Int) -> some View {
        let name = file.fileName ?? LocalizedStringResource(
            "clientMode.file.number", defaultValue: "File \(index + 1)"
        ).resolved(in: locale)
        return HStack(spacing: Spacing.row) {
            if let thumbnail = file.thumbnail {
                DataImage(data: thumbnail)
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                    .accessibilityHidden(true)
            } else {
                IconTile(icon: .document, area: .forms)
            }
            Text(verbatim: name)
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { viewModel.removeFile(at: index, for: question) } label: {
                Text("clientMode.file.remove").frame(minHeight: Spacing.touchTarget)
            }
            .buttonStyle(.belloLink)
            .accessibilityLabel(Text(LocalizedStringResource(
                "clientMode.file.removeNamed", defaultValue: "Remove \(name)"
            )))
            .accessibilityIdentifier("clientMode.file.remove.\(index + 1)")
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .accessibilityIdentifier("clientMode.file.\(index + 1)")
    }
}
