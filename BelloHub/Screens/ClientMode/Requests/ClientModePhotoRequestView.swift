//
//  ClientModePhotoRequestView.swift
//  BelloHub
//

import SwiftUI

/// A photo request in client mode (F9c): what for and how many, her words on how to take them, and one tile per photo
/// ("Photo 1 · Front"). A tile opens the camera; a photo taken shows with Redo. The photos land in the client's photos
/// with the request's purpose, marked "From the client", like the ones a link brings.
struct ClientModePhotoRequestView: View {
    let viewModel: ClientModeViewModel
    let question: PublicForm.Question
    @State private var takingPlace: Int?
    @State private var showsCamera = false
    @Environment(\.locale) private var locale

    private var count: Int { FormRequestRules.clamped(question.photo?.count ?? 1, to: FormRequestRules.photoCounts) }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text(spoken: summary, locale: locale)
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
            if let details = question.photo?.details {
                Text(verbatim: details)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if question.photo?.showsTips ?? true {
                StatusLine(text: Text("formTest.request.tips"), icon: .info)
            }
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
                ForEach(0..<count, id: \.self) { place in tile(place) }
            }
            if viewModel.isPreparing {
                StatusLine(text: Text("clientMode.photo.preparing"), icon: .camera, isBusy: true)
            }
            if viewModel.itemFailed {
                StatusLine(text: Text("clientMode.item.failed"), icon: .alert, tone: .attention)
                    .accessibilityIdentifier("clientMode.item.failed")
            }
            if !ClientModeCapture.isAvailable {
                StatusLine(text: Text("clientMode.camera.unavailable"), icon: .camera)
            }
        }
        .clientModeCamera(isPresented: $showsCamera, viewModel: viewModel) { data in
            guard let place = takingPlace else { return }
            Task { await viewModel.takePhoto(data, at: place, for: question) }
        }
    }

    @ViewBuilder
    private func tile(_ place: Int) -> some View {
        let label = label(place)
        if let photo = viewModel.answers.photos[question.id]?[place] {
            VStack(spacing: Spacing.xs) {
                DataImage(data: photo.thumbnail)
                    .frame(width: 96, height: 128)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                    .accessibilityLabel(Text(verbatim: label))
                    .accessibilityIdentifier("clientMode.photo.\(place + 1)")
                Button { take(place) } label: {
                    Text("clientMode.redo").frame(minHeight: Spacing.touchTarget)
                }
                .buttonStyle(.belloLink)
                .accessibilityLabel(Text(LocalizedStringResource(
                    "clientMode.redo.photo", defaultValue: "Redo: \(label)"
                )))
                .accessibilityIdentifier("clientMode.photo.redo.\(place + 1)")
            }
        } else {
            Button { take(place) } label: {
                PhotoAddTile(icon: .camera, title: Text(spoken: label, locale: locale))
            }
            .buttonStyle(.plain)
            .disabled(!ClientModeCapture.isAvailable || viewModel.isPreparing)
            .accessibilityIdentifier("clientMode.photo.take.\(place + 1)")
        }
    }

    private func take(_ place: Int) {
        takingPlace = place
        showsCamera = true
    }

    /// "Photo 1 · Front", or "Photo 1" when the request names none.
    private func label(_ place: Int) -> String {
        let number = LocalizedStringResource("clientMode.photo.number", defaultValue: "Photo \(place + 1)")
            .resolved(in: locale)
        guard let labels = question.photo?.labels, labels.indices.contains(place) else { return number }
        let name = labels[place]
        return "\(number) · \(name)"
    }

    /// "Before · 3 photos".
    private var summary: String {
        [
            (question.photo?.purpose ?? .before).title.resolved(in: locale),
            FormsWording.photoCount(count).resolved(in: locale)
        ].joined(separator: " · ")
    }
}
