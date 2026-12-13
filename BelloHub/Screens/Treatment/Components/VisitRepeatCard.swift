//
//  VisitRepeatCard.swift
//  BelloHub
//

import SwiftUI

/// "Repeat the last one?" with the day it was and how many fields it brings (D163, R7). One touch copies them, with
/// Undo; which parts is in the menu. It leaves once there is nothing left to bring.
struct VisitRepeatCard: View {
    let day: String
    let count: Int
    let onRepeat: () -> Void

    @Environment(\.locale) private var locale

    private var fieldsText: String {
        LocalizedStringResource("visitForm.repeat.count", defaultValue: "\(count) fields").resolved(in: locale)
    }

    private var detail: String { "\(day) · \(fieldsText)" }

    var body: some View {
        RowWithEnd(title: LocalizedStringResource("visitForm.repeat.title").resolved(in: locale)) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("visitForm.repeat.title").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                // Read "Nov 23, 2 fields", not " · " (W8 audit).
                Text(verbatim: detail, spokenAs: [day, fieldsText], locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.ink)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        } end: {
            Button(action: onRepeat) { Text("visitForm.repeat.action") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("treatmentFlow.form.reuseButton")
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(IconTile.Area.clients.wash, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .environment(\.isOnMist, true)
    }
}
