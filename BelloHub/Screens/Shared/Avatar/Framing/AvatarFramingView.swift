//
//  AvatarFramingView.swift
//  BelloHub
//

import SwiftUI

/// Move and scale (PHOTO-2; owner, 2026-11-28: "when I put a photo I couldn't frame it to see how it would look, as so
/// many apps do"): the photo she picked, took or already has, under a circle, to pinch, drag or double-tap until the
/// circle shows what she wants. Choose keeps exactly that square. The same step as Contacts'.
///
/// A custom screen on purpose (CLAUDE.md section 4): the native `PhotosPicker` cannot crop, and the system camera's
/// square editing (`allowsEditing`) exists for the camera only, so a library photo had no framing at all and the two
/// sources felt different. Everything around the canvas is native: the navigation bar and its title, Cancel (✕) and
/// Choose (✓) in the toolbar.
///
/// Dark in both appearances (`FramingPalette`). The canvas is laid out left to right in every language: a photo is
/// never mirrored, so a drag and "Move left" go the way the photo goes. VoiceOver reads the canvas as one adjustable
/// element (swipe up or down to zoom, actions to move). A double tap or a VoiceOver step animates unless Reduce Motion
/// is on; the fingers are always followed directly.
struct AvatarFramingView: View {
    /// Nil while the photo is read (still downloading from iCloud, or being decrypted): a spinner, Choose disabled.
    let photo: AvatarFramingPhoto?
    let onCancel: () -> Void
    /// The framed square, as fractions of the photo (`AvatarFraming.cropRect`).
    let onChoose: (CGRect) -> Void

    @State private var framing: AvatarFraming?
    /// The last pinch or drag seen, committed when the fingers lift (`adjustment` is already reset by then).
    @State private var lastAdjustment: AvatarFraming.Adjustment?
    @GestureState private var adjustment: AvatarFraming.Adjustment?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.locale) private var locale

    /// The circle keeps this far from the safe area's edges.
    private static let margin = Spacing.md

    /// What is drawn: the committed framing with the pinch or drag in progress on top.
    private var shown: AvatarFraming? {
        guard let framing else { return nil }
        return adjustment.map { framing.adjusted(by: $0) } ?? framing
    }

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(FramingPalette.surround.ignoresSafeArea())
                .navigationTitle(Text("avatarFraming.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbar }
        }
        .preferredColorScheme(.dark)
        .onChange(of: photo?.id, initial: true) {
            framing = photo.map { AvatarFraming(pixelSize: $0.pixelSize) }
        }
        // The step can replace the camera inside the same cover, where VoiceOver would not notice a new screen.
        .announcesScreen("avatarFraming.title")
    }

    @ViewBuilder
    private var content: some View {
        if let photo, let shown {
            canvas(photo, framing: shown)
        } else {
            ProgressView()
                .tint(FramingPalette.label)
                .accessibilityLabel(Text("avatarPhoto.viewer.loading"))
                .accessibilityIdentifier("avatarFraming.loading")
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel, action: onCancel)
                .accessibilityIdentifier("avatarFraming.cancel")
                .keyboardShortcut(.cancelAction)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button(role: .confirm) { choose() } label: {
                Label { Text("avatarFraming.choose") } icon: { Image(icon: .check) }
            }
            .disabled(framing == nil)
            .accessibilityIdentifier("avatarFraming.choose")
            .keyboardShortcut(.defaultAction)
        }
    }

    // MARK: - Canvas

    private func canvas(_ photo: AvatarFramingPhoto, framing: AvatarFraming) -> some View {
        GeometryReader { proxy in
            let circle = AvatarFraming.circle(in: proxy.size, safeArea: proxy.safeAreaInsets, margin: Self.margin)
            ZStack(alignment: .topLeading) {
                Image(decorative: photo.preview, scale: 1)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: framing.size.width * circle.width, height: framing.size.height * circle.width)
                    .position(
                        x: circle.midX + framing.offset.width * circle.width,
                        y: circle.midY + framing.offset.height * circle.width
                    )
                    .accessibilityIgnoresInvertColors()
                Path { path in
                    path.addRect(CGRect(origin: .zero, size: proxy.size))
                    path.addEllipse(in: circle)
                }
                .fill(FramingPalette.scrim, style: FillStyle(eoFill: true))
                Circle()
                    .strokeBorder(FramingPalette.ring, lineWidth: FramingPalette.ringWidth)
                    .frame(width: circle.width, height: circle.height)
                    .position(x: circle.midX, y: circle.midY)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .contentShape(Rectangle())
            .gesture(adjusting(in: circle))
            .simultaneousGesture(doubleTap(in: circle))
        }
        .ignoresSafeArea()
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("avatarFraming.photo"))
        .accessibilityValue(Text(zoomValue(framing)))
        .accessibilityHint(Text("avatarFraming.photo.hint"))
        .accessibilityAddTraits(.isImage)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: change { $0.stepped(in: true) }
            case .decrement: change { $0.stepped(in: false) }
            @unknown default: break
            }
        }
        .accessibilityZoomAction { action in change { $0.stepped(in: action.direction == .zoomIn) } }
        .accessibilityActions {
            ForEach(AvatarFraming.Direction.allCases, id: \.self) { direction in
                if framing.canMove(direction) {
                    Button { change { $0.moved(direction) } } label: { moveLabel(direction) }
                }
            }
        }
        .accessibilityIdentifier("avatarFraming.photo")
    }

    /// A pinch and a drag at once, as in Photos: the photo zooms around where the fingers landed and follows them.
    private func adjusting(in circle: CGRect) -> some Gesture {
        SimultaneousGesture(MagnifyGesture(), DragGesture())
            .updating($adjustment) { value, state, _ in
                state = Self.adjustment(value, in: circle)
            }
            .onChanged { value in lastAdjustment = Self.adjustment(value, in: circle) }
            .onEnded { _ in
                if let lastAdjustment { framing = framing?.adjusted(by: lastAdjustment) }
                lastAdjustment = nil
            }
    }

    private func doubleTap(in circle: CGRect) -> some Gesture {
        SpatialTapGesture(count: 2).onEnded { value in
            change { $0.toggledZoom(around: AvatarFraming.anchor(of: value.location, in: circle)) }
        }
    }

    // MARK: - Private

    private static func adjustment(
        _ value: SimultaneousGesture<MagnifyGesture, DragGesture>.Value, in circle: CGRect
    ) -> AvatarFraming.Adjustment {
        AvatarFraming.Adjustment(
            magnification: value.first?.magnification, pinchStart: value.first?.startLocation,
            translation: value.second?.translation, circle: circle
        )
    }

    private func change(_ transform: (AvatarFraming) -> AvatarFraming) {
        guard let framing else { return }
        withAnimation(reduceMotion ? nil : Motion.ease(Motion.Duration.change)) {
            self.framing = transform(framing)
        }
    }

    private func choose() {
        guard let framing else { return }
        onChoose(framing.cropRect)
    }

    private func zoomValue(_ framing: AvatarFraming) -> LocalizedStringResource {
        let percent = Double(framing.zoom).formatted(.percent.precision(.fractionLength(0)).locale(locale))
        return LocalizedStringResource("avatarFraming.zoom", defaultValue: "Zoom \(percent)")
    }

    private func moveLabel(_ direction: AvatarFraming.Direction) -> Text {
        switch direction {
        case .up: Text("avatarFraming.moveUp")
        case .down: Text("avatarFraming.moveDown")
        case .left: Text("avatarFraming.moveLeft")
        case .right: Text("avatarFraming.moveRight")
        }
    }
}

#if DEBUG
#Preview {
    AvatarFramingView(photo: nil, onCancel: {}, onChoose: { _ in })
}
#endif
