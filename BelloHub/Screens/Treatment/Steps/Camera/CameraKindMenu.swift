//
//  CameraKindMenu.swift
//  BelloHub
//

import SwiftUI

/// Before, After or Progress as the screen's title and menu in the top bar (D143c): the native menu, opened with the
/// app's choice (`PhotoKindRules`) already marked.
struct CameraKindMenu: View {
    let viewModel: CameraViewModel

    var body: some View {
        Menu {
            Picker(selection: kind) {
                ForEach(PhotoKind.allCases) { kind in
                    Text(kind.title).tag(kind).accessibilityIdentifier("treatmentFlow.camera.kind.\(kind.rawValue)")
                }
            } label: {
                Text("treatmentFlow.photos.kind")
            }
        } label: {
            HStack(spacing: Spacing.xs) {
                Text(viewModel.kind.title).font(Typography.bodyStrong)
                Image(icon: .chevronDown).font(Typography.footnoteStrong).accessibilityHidden(true)
            }
            .foregroundStyle(CameraPalette.label)
            .fixedSize()
        }
        .buttonStyle(.glass)
        .accessibilityAddTraits(.isHeader)
        .accessibilityHint(Text("treatmentFlow.camera.kind.hint"))
        .accessibilityIdentifier("treatmentFlow.camera.kindPicker")
    }

    private var kind: Binding<PhotoKind> {
        Binding(get: { viewModel.kind }, set: { new in Task { await viewModel.choose(new) } })
    }
}
