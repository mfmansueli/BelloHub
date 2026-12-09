//
//  View+FormImportSourcePicker.swift
//  BelloHub
//

import SwiftUI
import UniformTypeIdentifiers

extension View {
    /// The system pickers of the paper door (`FormImportSourcePicker`): set `start` to open one.
    func formImportSourcePicker(
        start: Binding<FormImportStart?>,
        scanner: any DocumentScanning = VisionDocumentScanning.make(),
        allowedContentTypes: [UTType] = FormTextReader.contentTypes,
        onPick: @escaping (Result<FormImportSource, FormTextReadError>) -> Void
    ) -> some View {
        modifier(FormImportSourcePicker(
            start: start, scanner: scanner, allowedContentTypes: allowedContentTypes, onPick: onPick
        ))
    }
}
