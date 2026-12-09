//
//  FormImportSourcePicker.swift
//  BelloHub
//

import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// The system pickers behind the paper door (forms plan decision 7, F1-ia): the document camera, the photo library and
/// the file importer, opened when `start` is set and handing back what she picked. One owner for the three, used by the
/// door on Forms and consents, by the import's own list after a failed read, and by the consent editor's "Scan paper"
/// and "From a file" (F5a). Cancelling a picker hands back nothing, so the screen under it simply stays. A UI test with
/// `-uiFormImport` gets the scripted reader's paper at once, since it can drive none of the pickers.
struct FormImportSourcePicker: ViewModifier {
    @Binding var start: FormImportStart?
    let scanner: any DocumentScanning
    let allowedContentTypes: [UTType]
    let onPick: (Result<FormImportSource, FormTextReadError>) -> Void

    @State private var isScanning = false
    @State private var isImportingFile = false
    @State private var isPickingPhoto = false
    @State private var pickedPhoto: PhotosPickerItem?

    func body(content: Content) -> some View {
        content
            .onChange(of: start) { _, start in
                guard let start else { return }
                self.start = nil
                open(start)
            }
            .systemFullScreenCover(isPresented: $isScanning) {
                DocumentScannerSheet { pages in
                    isScanning = false
                    if let pages { onPick(.success(.images(pages))) }
                }
                .ignoresSafeArea()
            }
            .fileImporter(isPresented: $isImportingFile, allowedContentTypes: allowedContentTypes) { outcome in
                switch outcome {
                case .success(let url): onPick(.success(.file(url)))
                case .failure: onPick(.failure(.unreadable))
                }
            }
            .photosPicker(isPresented: $isPickingPhoto, selection: $pickedPhoto, matching: .images)
            .onChange(of: pickedPhoto) { _, item in
                guard let item else { return }
                Task { await load(item) }
            }
    }

    /// Whether the menu offers Scan: the iPhone has the document camera, or a UI test scripts it.
    static func canScan(with scanner: any DocumentScanning = VisionDocumentScanning.make()) -> Bool {
        #if DEBUG
        if LaunchOptions.current.formImport.fixture != nil { return true }
        #endif
        return scanner.isAvailable || scanner.answersAtOnce
    }

    private func open(_ start: FormImportStart) {
        #if DEBUG
        if LaunchOptions.current.formImport.fixture != nil {
            onPick(.success(.images([])))
            return
        }
        #endif
        switch start {
        case .scan:
            if scanner.answersAtOnce {
                onPick(.success(.images(scanner.scriptedPages())))
            } else if scanner.isAvailable {
                isScanning = true
            } else {
                // A simulator or an iPhone without the document camera: the library and the files still work.
                onPick(.failure(.unreadable))
            }
        case .photos: isPickingPhoto = true
        case .files: isImportingFile = true
        }
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { pickedPhoto = nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            onPick(.failure(.unreadable))
            return
        }
        onPick(.success(.images([data])))
    }
}
