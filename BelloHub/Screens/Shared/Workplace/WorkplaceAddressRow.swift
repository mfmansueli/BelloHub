//
//  WorkplaceAddressRow.swift
//  BelloHub
//

import SwiftUI

/// Her place's address in "Where do you see clients?" (D115): a field-like row that opens the address search, or,
/// once she picked one, the address with Change. Under it, one line on who sees it. The setup's step and More, Booking
/// page share it.
struct WorkplaceAddressRow: View {
    let location: BusinessLocation?
    /// The label above; nil when a section header already names it (Booking page).
    var title: LocalizedStringKey? = "workplace.address.optional"
    /// The line under it (who sees the address); nil hides it.
    var note: LocalizedStringKey? = "workplace.address.note"
    let identifierPrefix: String
    let onSearch: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if let title {
                Text(title)
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
            }
            if let location, BusinessLocationFormat.isComplete(location) {
                chosen(location)
            } else {
                searchButton
            }
            if let note { FooterNote(text: note, icon: .lock) }
        }
    }

    /// Looks like a field, so she knows to tap it and type; the search itself is a sheet with the system search field.
    private var searchButton: some View {
        Button(action: onSearch) {
            HStack(spacing: Spacing.sm) {
                Image(icon: .search).foregroundStyle(Palette.ink2).accessibilityHidden(true)
                Text("workplace.address.search").font(Typography.body).foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: 52)
            .background(Palette.sunken, in: fieldShape)
            .fieldBorder(focused: false, in: fieldShape)
            .contentShape(fieldShape)
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("\(identifierPrefix).addressSearchButton")
    }

    private func chosen(_ location: BusinessLocation) -> some View {
        HStack(spacing: Spacing.row) {
            ListRowContent(title: Text(verbatim: location.street)) {
                IconTile(icon: .mapPin, tint: .neutral)
            } details: {
                if !location.city.isEmpty { Text(verbatim: location.city) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("\(identifierPrefix).address")
            Button(action: onSearch) { Text("workplace.address.change") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("\(identifierPrefix).addressChangeButton")
        }
        .padding(.leading, Spacing.md)
        .padding(.trailing, Spacing.sm)
        .padding(.vertical, Spacing.sm)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
    }

    private var fieldShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }
}
