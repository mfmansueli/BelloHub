//
//  ClientModeCameraModifier.swift
//  BelloHub
//

import SwiftUI

/// Opens the system camera full screen for client mode (`CameraPhotoPicker`, the client photo flow's; Retake and
/// Use Photo are the system's) and hands back the picture. A UI test with `-uiCamera scripted` (DEBUG) gets a
/// generated picture at once instead (`ClientModeCapture`). While the camera is up the idle lock waits.
struct ClientModeCameraModifier: ViewModifier {
    @Binding var isPresented: Bool
    var prefersFrontCamera = false
    let viewModel: ClientModeViewModel
    let onPhoto: (Data) -> Void

    func body(content: Content) -> some View {
        content
            .belloFullScreenCover(isPresented: showsCamera) {
                CameraPhotoPicker(prefersFrontCamera: prefersFrontCamera) { data in
                    isPresented = false
                    if let data { onPhoto(data) }
                }
                .ignoresSafeArea()
            }
            .onChange(of: isPresented) { _, presented in
                viewModel.isCapturing = presented
                viewModel.noteActivity()
                #if DEBUG
                if presented, ClientModeCapture.isScripted {
                    isPresented = false
                    onPhoto(ClientModeCapture.scriptedPhoto())
                }
                #endif
            }
    }

    private var showsCamera: Binding<Bool> {
        Binding(get: { isPresented && !ClientModeCapture.isScripted }, set: { isPresented = $0 })
    }
}

extension View {
    /// The camera of client mode (`ClientModeCameraModifier`).
    func clientModeCamera(
        isPresented: Binding<Bool>, front: Bool = false, viewModel: ClientModeViewModel,
        onPhoto: @escaping (Data) -> Void
    ) -> some View {
        modifier(ClientModeCameraModifier(
            isPresented: isPresented, prefersFrontCamera: front, viewModel: viewModel, onPhoto: onPhoto
        ))
    }
}
