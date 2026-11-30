//
//  CameraFrameLayout.swift
//  BelloHub
//

import SwiftUI

/// The camera's two screens, live and review, as one layout (VISIT-2 item 31): the 3:4 photo frame sits between what
/// is above it and the controls under it, and nothing is ever drawn over it. The controls are measured first and keep
/// the height their words need; only past half the screen (the largest text sizes on a small iPhone) do they scroll on
/// their own, so the frame keeps a usable size. The frame takes what is left and stays 3:4, the shape of the photo the
/// camera saves (`.photo` preset, portrait), so what she frames is what is kept.
struct CameraFrameLayout<Top: View, Frame: View, Controls: View>: View {
    @ViewBuilder var top: Top
    @ViewBuilder var frame: Frame
    @ViewBuilder var controls: Controls

    /// The most of the screen the controls take before they scroll.
    private static var controlsShare: CGFloat { 0.5 }

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: Spacing.md) {
                top
                    .layoutPriority(1)
                // A clear 3:4 shape gives the size; the picture fills it and is cut to it, so a photo or a preview of
                // another shape never pushes the frame out of 3:4.
                Color.clear
                    .aspectRatio(3 / 4, contentMode: .fit)
                    .overlay { frame }
                    .clipShape(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, Spacing.gutter)
                ViewThatFits(in: .vertical) {
                    bar
                    ScrollView { bar }
                        .scrollBounceBehavior(.basedOnSize)
                }
                .frame(maxHeight: proxy.size.height * Self.controlsShare)
                .layoutPriority(1)
            }
            .padding(.top, Spacing.sm)
        }
    }

    private var bar: some View {
        FlowBottomBar { controls }
    }
}
