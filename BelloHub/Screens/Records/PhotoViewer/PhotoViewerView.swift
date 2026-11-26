//
//  PhotoViewerView.swift
//  BelloHub
//

import SwiftUI

/// The photo viewer, presented as a full-screen cover from the record's Photos and from Visit details. It reads the
/// vault from the environment and hands it to `PhotoViewerContentView`, which owns the ViewModel.
struct PhotoViewerView: View {
    let request: PhotoViewerRequest
    @Environment(VaultService.self) private var vault

    var body: some View {
        PhotoViewerContentView(request: request, vault: vault)
    }
}
