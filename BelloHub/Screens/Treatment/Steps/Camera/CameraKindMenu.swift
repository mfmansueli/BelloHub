//
//  CameraKindMenu.swift
//  BelloHub
//

import SwiftUI

/// Before, After or Progress as the screen's title and menu in the top bar (D143c): the native menu, opened with the
/// app's choice (`PhotoKindRules`) already marked.
struct CameraKindMenu: View {
    let viewModel: CameraViewModel
    /// The screen's text size: the bar holds its own content at a smaller one.
    let textSize: DynamicTypeSize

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
            .padding(.horizontal, Spacing.md)
            .frame(height: Spacing.touchTarget)
            .cameraControlSurface(Capsule())
            .frame(minHeight: Spacing.gloveTarget)
            .contentShape(Rectangle())
            // The largest the bar's height holds; past it, a long press shows the name large.
            .dynamicTypeSize(min(textSize, .accessibility1))
        }
        .accessibilityShowsLargeContentViewer {
            Text(viewModel.kind.title)
        }
        .accessibilityAddTraits(.isHeader)
        .accessibilityHint(Text("treatmentFlow.camera.kind.hint"))
        .accessibilityIdentifier("treatmentFlow.camera.kindPicker")
    }

    private var kind: Binding<PhotoKind> {
        Binding(get: { viewModel.kind }, set: { new in Task { await viewModel.choose(new) } })
    }
}
