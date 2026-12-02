//
//  CameraStepView.swift
//  BelloHub
//

import SwiftUI

/// 5.8 Camera: the app's own camera, so a photo is saved only in Bello and never in the camera roll (D143). A thin
/// wrapper: it reads the Services and the camera from the environment for `CameraStepContentView`, which owns the
/// ViewModel.
struct CameraStepView: View {
    let viewModel: TreatmentFlowViewModel
    let kind: PhotoKind

    @Environment(PermissionService.self) private var permissions
    @Environment(\.cameraCapture) private var camera

    init(viewModel: TreatmentFlowViewModel, kind: PhotoKind) {
        self.viewModel = viewModel
        self.kind = kind
    }

    var body: some View {
        CameraStepContentView(
            viewModel: CameraViewModel(flow: viewModel, kind: kind, camera: camera, permissions: permissions)
        )
    }
}
