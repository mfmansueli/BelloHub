//
//  PaperSourcePicker.swift
//  BelloHub
//

import PhotosUI
import SwiftUI

/// "First, the paper" (D188 H2.4, H2.5): three tiles, Scan, Photo and File, because the paper is what she has in her
/// hand. The signed paper and a file she keeps for a client use the same tiles. Scan uses the document camera (CLI-15)
/// and is left out where there is none (the simulator); Photo opens her library; File opens Files (iCloud Drive, a
/// WhatsApp download). What she picks goes back to the sheet's ViewModel, which prepares and seals it.
struct PaperSourcePicker: View {
    /// "consent" or "clientFile": the tiles are `<prefix>.scanButton`, `.addPhotoButton`, `.addFileButton`.
    let identifierPrefix: String
    let allowedFileTypes: [UTType]
    let onScan: ([Data]) -> Void
    let onPhoto: (Data) -> Void
    let onFile: (Result<URL, any Error>) -> Void
    let onUnavailable: () -> Void

    @State private var pickedPhoto: PhotosPickerItem?
    @State private var isImportingFile = false
    @State private var isPickingPhoto = false
    @State private var isScanning = false
    private let scanner: any DocumentScanning = VisionDocumentScanning.make()

    var body: some View {
        // Side by side while every word of every tile fits a third; stacked otherwise. A `ViewThatFits` of an HStack
        // and a VStack swapped copies of the tiles, which the Dynamic Type audit read as text that does not scale (ar
        // and hi, 2026-12-06); `FittingRow` keeps each tile and its words in place.
        FittingRow(spacing: Spacing.sm, fillsWidth: true) { tiles }
        .systemFullScreenCover(isPresented: $isScanning) {
            DocumentScannerSheet { pages in
                isScanning = false
                if let pages { onScan(pages) }
            }
            .ignoresSafeArea()
        }
        .onChange(of: pickedPhoto) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
        .photosPicker(isPresented: $isPickingPhoto, selection: $pickedPhoto, matching: .images)
        .fileImporter(isPresented: $isImportingFile, allowedContentTypes: allowedFileTypes) { onFile($0) }
    }

    @ViewBuilder
    private var tiles: some View {
        if scanner.isAvailable {
            Button(action: scan) {
                Tile(icon: .scan, title: "paper.scan", detail: "paper.scan.detail")
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("\(identifierPrefix).scanButton")
        }
        Button { isPickingPhoto = true } label: {
            Tile(icon: .image, title: "paper.photo", detail: "paper.photo.detail")
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("\(identifierPrefix).addPhotoButton")
        Button { isImportingFile = true } label: {
            Tile(icon: .paperclip, title: "paper.file", detail: "paper.file.detail")
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("\(identifierPrefix).addFileButton")
    }

    /// One tile: its icon, what it does and where from. Its ideal width is its widest word, so a row of tiles stays
    /// side by side while the words wrap between them and never inside one (ROW-1).
    struct Tile: View {
        let icon: Icon
        let title: LocalizedStringResource
        let detail: LocalizedStringResource

        @Environment(\.locale) private var locale
        @Environment(\.dynamicTypeSize) private var dynamicTypeSize
        @Environment(\.legibilityWeight) private var legibilityWeight

        var body: some View {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                IconTile(icon: icon, area: .forms)
                    .accessibilityHidden(true)
                Text(title.localized(in: locale)).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(detail.localized(in: locale)).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(idealWidth: widestWord, alignment: .leading)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .topLeading)
            .belloCard(cornerRadius: Radius.tile)
            .environment(\.isOnMist, false)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }

        private var widestWord: CGFloat {
            let title = Typography.bodyStrong.widestWord(
                of: WordFitLayout.words(of: title.resolved(in: locale)), at: dynamicTypeSize,
                legibilityWeight: legibilityWeight
            )
            let detail = Typography.meta.widestWord(
                of: WordFitLayout.words(of: detail.resolved(in: locale)), at: dynamicTypeSize,
                legibilityWeight: legibilityWeight
            )
            return max(title, detail, IconTile.side)
        }
    }

    private func scan() {
        if scanner.answersAtOnce {
            onScan(scanner.scriptedPages())
        } else {
            isScanning = true
        }
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { pickedPhoto = nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else { return onUnavailable() }
        onPhoto(data)
    }
}

#if DEBUG
#Preview {
    PaperSourcePicker(
        identifierPrefix: "preview", allowedFileTypes: [.pdf], onScan: { _ in }, onPhoto: { _ in }, onFile: { _ in },
        onUnavailable: {}
    )
    .padding()
    .background(MistBackdrop())
}
#endif
