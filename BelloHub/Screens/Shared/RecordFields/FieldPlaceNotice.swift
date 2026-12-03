//
//  FieldPlaceNotice.swift
//  BelloHub
//

import SwiftUI

/// Where a field's answers show, at the top of the field sheet (boards 8E, 8F): the place was fixed by the door she
/// came through, so this is read, not chosen.
struct FieldPlaceNotice: View {
    let place: RecordFieldPlace

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        layout {
            Image(icon: place.icon)
                .font(Typography.body)
                .foregroundStyle(Palette.peachText)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(place.title.localized(in: locale))
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.peachText)
                Text(place.meaning.localized(in: locale))
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.md)
        .background(Palette.peachWash, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("fieldEditor.place.\(place.rawValue)")
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.row))
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        ForEach(RecordFieldPlace.allCases) { FieldPlaceNotice(place: $0) }
    }
    .padding()
    .background(Palette.bg)
}
