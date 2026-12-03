//
//  FirstVisitChip.swift
//  BelloHub
//

import SwiftUI

/// "First visit" on a visit's row or card (9A, 9E): the one thing about it worth a pill when nothing is wrong.
struct FirstVisitChip: View {
    var body: some View {
        StatusChip(label: "clients.badge.new", style: StatusPalette.info)
            .accessibilityIdentifier("appointment.firstVisitChip")
    }
}
