//
//  ClientCover.swift
//  BelloHub
//

import SwiftUI

/// The top of a client's record (C1 to C3, C6): her photo as wide as the screen, up to its top edge, with her name, the
/// one line that matters now and her labels over its dark end. In dark the photo melts into the page; in light it ends
/// in two rounded corners. With no photo, her initials stand on the drifting mist of the page. A tap on the photo or
/// the initials opens the photo menu.
struct ClientCover: View {
    let client: Client
    let line: ClientCoverLine
    /// "Suggested return by …", on its own line; nil unless the next step is to book.
    let suggestedReturn: Date?
    let chips: [ClientProfileChip]
    let formatters: Formatters
    let now: Date
    /// The bar above, plus how far she pulls the page down: the photo goes up to the edge behind both.
    let topInset: CGFloat
    let onEdit: () -> Void
    let onOpenLast: (BeforeVisitSummary.LastTime) -> Void

    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.locale) private var locale

    private static let photoHeight: CGFloat = 300

    private var hasPhoto: Bool { photos?.hasPhoto(client.id) == true }

    var body: some View {
        if hasPhoto { photoCover } else { monogramCover }
    }

    // MARK: - With a photo

    private var photoCover: some View {
        words(onPhoto: true)
            .padding(.bottom, Spacing.lg)
            .background(alignment: .bottom) { wordsShade }
            .frame(maxWidth: .infinity, minHeight: Self.photoHeight, alignment: .bottom)
            .background {
                EditablePhoto(
                    name: client.name, ownerID: client.id, identifier: "clientProfile.photoMenu"
                ) { isSaving in
                    ClientCoverPhoto(name: client.name, ownerID: client.id)
                        .overlay(alignment: .top) { barShade }
                        .mask { photoEnd }
                        .overlay { if isSaving { ProgressView() } }
                        .contentShape(Rectangle())
                }
                .padding(.top, -topInset)
            }
            .mask { coverShape.padding(.top, -topInset) }
    }

    /// Behind the status bar and the bar's buttons.
    private var barShade: some View {
        LinearGradient(
            colors: [CoverPalette.shade.opacity(CoverPalette.barOpacity), CoverPalette.shade.opacity(0)],
            startPoint: .top, endPoint: .bottom
        )
        .frame(height: CoverPalette.rise)
    }

    /// As tall as the words plus its rise, whatever the text size, so no word is ever on the bare photo. In dark it
    /// ends softly under the last word, with the photo.
    private var wordsShade: some View {
        let shade = CoverPalette.shade.opacity(CoverPalette.wordsOpacity)
        let clear = CoverPalette.shade.opacity(0)
        return VStack(spacing: 0) {
            LinearGradient(colors: [clear, shade], startPoint: .top, endPoint: .bottom)
                .frame(height: CoverPalette.rise)
            shade
            LinearGradient(
                colors: [shade, colorScheme == .dark ? clear : shade], startPoint: .top, endPoint: .bottom
            )
            .frame(height: Spacing.lg)
        }
        .padding(.top, -CoverPalette.rise)
        .allowsHitTesting(false)
    }

    /// In dark the photo melts into the page; in light it stays whole to its rounded corners.
    private var photoEnd: some View {
        VStack(spacing: 0) {
            Rectangle()
            LinearGradient(
                colors: [.black, colorScheme == .dark ? .clear : .black], startPoint: .top, endPoint: .bottom
            )
            .frame(height: CoverPalette.rise)
        }
    }

    private var coverShape: UnevenRoundedRectangle {
        let corner = colorScheme == .dark ? 0 : Radius.hero
        return UnevenRoundedRectangle(
            bottomLeadingRadius: corner, bottomTrailingRadius: corner, style: .continuous
        )
    }

    // MARK: - With no photo

    private var monogramCover: some View {
        VStack(spacing: Spacing.sm) {
            EditablePhoto(name: client.name, ownerID: client.id, identifier: "clientProfile.photoMenu") { isSaving in
                Text(verbatim: Initials.make(from: client.name, locale: locale))
                    .font(Typography.monogram)
                    .dynamicTypeSize(.large)
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, Spacing.md)
                    .opacity(isSaving ? 0 : 1)
                    .overlay { if isSaving { ProgressView() } }
                    .contentShape(Rectangle())
            }
            words(onPhoto: false)
        }
        .padding(.top, Spacing.lg)
        .padding(.bottom, Spacing.md)
        .frame(maxWidth: .infinity)
    }

    private func words(onPhoto: Bool) -> some View {
        ClientCoverWords(
            client: client, line: line, suggestedReturn: suggestedReturn, chips: chips, formatters: formatters,
            now: now, onPhoto: onPhoto, onEdit: onEdit, onOpenLast: onOpenLast
        )
    }
}

#if DEBUG
#Preview {
    ClientsPreviewHost { world in
        NavigationStack {
            ClientProfileView(clientID: world.seeded.ana, vault: world.vault, profile: world.profile, onOpen: { _ in })
        }
    }
}
#endif
