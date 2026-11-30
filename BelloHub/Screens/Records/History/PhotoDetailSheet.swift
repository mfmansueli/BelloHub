//
//  PhotoDetailSheet.swift
//  BelloHub
//

import SwiftUI

/// One photo, large, with the choice of who can see it. A photo is private by default; sharing it needs the client's
/// signed photo consent (D2), so without one only "Only me" is offered and the sheet says why.
struct PhotoDetailSheet: View {
    let photoID: UUID
    let viewModel: RecordHistoryViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            Group {
                if let photo = viewModel.photos.first(where: { $0.id == photoID }) {
                    content(photo)
                } else {
                    EmptyState(
                        icon: .image, title: Text("recordHistory.photo.missing.title"),
                        message: Text("recordHistory.photo.missing.message")
                    )
                    .accessibilityIdentifier("recordHistory.photo.missing")
                    .centeredOnScreen()
                }
            }
            .background(Palette.bg)
            .navigationTitle(Text("recordHistory.photo.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("recordHistory.photo.closeButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        .presentationDetents([.large])
    }

    private func content(_ photo: Photo) -> some View {
        let formatters = viewModel.business.formatters(displayLocale: locale)
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Color.clear
                    .aspectRatio(3 / 4, contentMode: .fit)
                    .overlay { RecordPhotoImage(photo: photo, useThumbnail: false, load: viewModel.imageData) }
                    .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(photoLabel(photo)))
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(photo.kind.title).font(Typography.section).foregroundStyle(Palette.ink)
                    Text(verbatim: formatters.dateTime(photo.takenAt)).font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                }
                if let message = viewModel.actionErrorMessage {
                    ErrorNotice(
                        message: message, actionTitle: "recordHistory.error.dismiss",
                        action: viewModel.dismissActionError
                    )
                }
                visibility(photo)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("recordHistory.photo.detail")
    }

    private func photoLabel(_ photo: Photo) -> LocalizedStringResource {
        let kind = photo.kind.title.resolved(in: locale)
        return LocalizedStringResource("recordHistory.photo.label", defaultValue: "\(kind) photo").localized(in: locale)
    }

    private func visibility(_ photo: Photo) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            // The shared menu row (ROW-1): who sees the photo, under its title when both do not fit whole.
            MenuRow(
                title: "recordHistory.photo.visibility",
                selection: Binding(get: { photo.visibility }, set: { viewModel.setVisibility($0, of: photo) }),
                value: photo.visibility.title.resolved(in: locale), minHeight: Spacing.touchTarget
            ) {
                ForEach(viewModel.visibilityOptions(for: photo), id: \.self) { option in
                    Text(option.title).tag(option)
                }
            }
            .disabled(viewModel.isWorking)
            .accessibilityIdentifier("recordHistory.photo.visibility")
            if !viewModel.hasPhotoConsent {
                // Level 1 (D125): it explains the option that is off.
                StatusLine(text: Text("recordHistory.photo.noConsent"), icon: .lock)
                    .accessibilityIdentifier("recordHistory.photo.noConsent")
            }
        }
    }
}
