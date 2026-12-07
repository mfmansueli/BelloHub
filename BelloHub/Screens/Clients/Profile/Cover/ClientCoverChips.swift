//
//  ClientCoverChips.swift
//  BelloHub
//

import SwiftUI

/// Her labels under the cover's line (C6): tags, what her history says and what is switched off. The ones that lead
/// somewhere act (CLI-07): the no-shows open their history, "Online booking stopped" and "Archived" open Edit, where
/// both are switched back.
struct ClientCoverChips: View {
    let chips: [ClientProfileChip]
    let clientID: UUID
    let onPhoto: Bool
    let onEdit: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        FlowLayout(isCentered: true) {
            ForEach(chips, id: \.self) { chip in chipView(chip) }
        }
    }

    @ViewBuilder
    private func chipView(_ chip: ClientProfileChip) -> some View {
        switch chip {
        case .noShows:
            NavigationLink(value: AgendaRoute.noShowHistory(clientID: clientID)) { tappable(chip) }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("clientProfile.chip.noShows")
        case .onlineBookingStopped, .archived:
            Button(action: onEdit) { tappable(chip) }
                .buttonStyle(.belloRow)
                .accessibilityHint(Text("clientProfile.chip.editHint"))
                .accessibilityIdentifier("clientProfile.chip.\(chip == .archived ? "archived" : "bookingStopped")")
        case .tag, .cancelsOften:
            look(chip, showsChevron: false)
        }
    }

    private func tappable(_ chip: ClientProfileChip) -> some View {
        look(chip, showsChevron: true)
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
    }

    private func look(_ chip: ClientProfileChip, showsChevron: Bool) -> some View {
        // A rounded rectangle, not a capsule: a long word of hers wraps onto a second line inside it.
        let shape = RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
        return HStack(spacing: Spacing.xs + Spacing.xxs) {
            text(chip).font(Typography.footnoteStrong)
            if showsChevron {
                Image(icon: .forward).iconFont(10, weight: .semibold).accessibilityHidden(true)
            }
        }
        .foregroundStyle(onPhoto ? PhotoOverlayPalette.ink : Palette.ink)
        .multilineTextAlignment(.leading)
        .padding(.horizontal, Spacing.row)
        .padding(.vertical, Spacing.xs)
        .frame(minHeight: 28)
        .background(onPhoto ? PhotoOverlayPalette.raised : Palette.roundFill, in: shape)
        // On a photo the edge keeps the chip apart from any picture; on the page it shows only with Increase Contrast.
        .overlay { if onPhoto { shape.strokeBorder(PhotoOverlayPalette.raisedEdge, lineWidth: 1) } }
        .contrastEdge(shape, isActive: !onPhoto)
        .accessibilityElement(children: .combine)
    }

    private func text(_ chip: ClientProfileChip) -> Text {
        switch chip {
        case .tag(let name):
            Text(verbatim: name)
        case .cancelsOften:
            Text("clientProfile.chip.cancelsOften")
        case .noShows(let count):
            Text(LocalizedStringResource("clientProfile.chip.noShows", defaultValue: "\(count) no-shows")
                .localized(in: locale))
        case .onlineBookingStopped:
            Text("clientProfile.chip.bookingStopped")
        case .archived:
            Text("clientProfile.chip.archived")
        }
    }
}
