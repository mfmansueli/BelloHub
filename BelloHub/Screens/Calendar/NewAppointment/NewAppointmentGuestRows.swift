//
//  NewAppointmentGuestRows.swift
//  BelloHub
//

import SwiftUI

/// The guests of a visit, the last rows of the card of what is booked: each is booked right after the client, with the
/// same service (D19), so each adds the service's time. A name is optional (D48: names are asked in person). With none
/// there is only the row that adds one, which says what a guest is.
struct NewAppointmentGuestRows: View {
    let names: [String]
    let canAdd: Bool
    let onAdd: () -> Void
    let onRename: (String, Int) -> Void
    let onRemove: (Int) -> Void

    var body: some View {
        ForEach(names.indices, id: \.self) { index in row(index) }
        if canAdd {
            Button(action: onAdd) {
                AddRowLabel(title: "newAppointment.guests.add", detail: "newAppointment.guests.note")
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.xs)
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("newAppointment.guests.addButton")
        } else {
            FooterNote(text: "newAppointment.guests.note", icon: .info)
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func row(_ index: Int) -> some View {
        HStack(spacing: Spacing.sm) {
            TextField(
                text: Binding(
                    get: { names.indices.contains(index) ? names[index] : "" },
                    set: { onRename($0, index) }
                ),
                prompt: Text.prompt("newAppointment.guests.name")
            ) { Text("newAppointment.guests.name") }
                .font(Typography.body).foregroundStyle(Palette.ink)
                .padding(.horizontal, Spacing.row)
                .frame(minHeight: 52)
                .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                .accessibilityIdentifier("newAppointment.guests.nameField.\(index)")
            Button { onRemove(index) } label: {
                Image(icon: .close)
                    .iconFont(15, weight: .semibold).foregroundStyle(Palette.ink)
                    .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
            }
            .accessibilityLabel(Text("newAppointment.guests.remove"))
            .accessibilityShowsLargeContentViewer()
            .accessibilityIdentifier("newAppointment.guests.removeButton.\(index)")
        }
        .padding(.leading, Spacing.row)
        .padding(.trailing, Spacing.xs)
        .padding(.vertical, Spacing.sm)
    }
}

#if DEBUG
#Preview {
    ListCard {
        NewAppointmentGuestRows(
            names: ["Lia"], canAdd: true, onAdd: {}, onRename: { _, _ in }, onRemove: { _ in }
        )
    }
    .padding()
    .background(MistBackdrop())
}
#endif
