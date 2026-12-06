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
    @State private var isScanning = false
    private let scanner: any DocumentScanning = VisionDocumentScanning.make()

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: Spacing.sm) { tiles }
            VStack(spacing: Spacing.sm) { tiles }
        }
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
        PhotosPicker(selection: $pickedPhoto, matching: .images) {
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

    /// One tile: its icon, what it does and where from. Its own view, so the photo picker's label can build it.
    struct Tile: View {
        let icon: Icon
        let title: LocalizedStringKey
        let detail: LocalizedStringKey

        /// The photo picker builds its label outside the main actor; the tile only keeps three values.
        nonisolated init(icon: Icon, title: LocalizedStringKey, detail: LocalizedStringKey) {
            self.icon = icon
            self.title = title
            self.detail = detail
        }

        var body: some View {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                IconTile(icon: icon, area: .forms)
                    .accessibilityHidden(true)
                Text(title).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(detail).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .topLeading)
            .belloCard(cornerRadius: Radius.tile)
            .environment(\.isOnMist, false)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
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
