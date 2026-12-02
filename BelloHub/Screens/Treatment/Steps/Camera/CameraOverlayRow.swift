//
//  CameraOverlayRow.swift
//  BelloHub
//

import SwiftUI
import TipKit

/// The controls along the bottom of the picture (D143e): the earlier photo on or off, how strongly it shows (only while
/// it is on), and 2x on the iPhones that have it.
struct CameraOverlayRow: View {
    @Bindable var viewModel: CameraViewModel

    private let tip = AlignmentTip()
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var motion

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            if viewModel.reference != nil {
                GlassIconButton(
                    icon: .overlay, label: Text("treatmentFlow.camera.reference.toggle"),
                    isOn: viewModel.showsReference
                ) {
                    viewModel.toggleReference()
                    tip.invalidate(reason: .actionPerformed)
                }
                .accessibilityIdentifier("treatmentFlow.camera.referenceToggle")
                .popoverTip(viewModel.showsReference ? tip : nil, arrowEdge: .bottom)
                if viewModel.showsReference {
                    OverlaySlider(
                        value: $viewModel.referenceOpacity, range: CameraViewModel.referenceOpacityRange,
                        label: Text("treatmentFlow.camera.reference.opacity"),
                        spokenValue: viewModel.referenceOpacity.formatted(
                            .percent.precision(.fractionLength(0)).locale(locale)
                        ),
                        identifier: "treatmentFlow.camera.referenceOpacity"
                    )
                    .transition(.opacity)
                }
            }
            if viewModel.offersZoom {
                GlassIconButton(
                    icon: .zoomIn, label: Text("treatmentFlow.camera.zoom"), isOn: viewModel.zoom == .close
                ) {
                    Task { await viewModel.toggleZoom() }
                }
                .accessibilityIdentifier("treatmentFlow.camera.zoomToggle")
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(2)
    }
}
