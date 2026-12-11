//
//  NoShowPolicyView.swift
//  BelloHub
//

import SwiftUI

/// The entry an appointment's "Change my rule" uses: Cancellations and no-shows opened at the no-shows (MR-P2, D285).
/// The name stays frozen until the closing renames (master plan W2), so lanes that already call it keep building.
struct NoShowPolicyView: View {
    let editor: BookingSetupEditor
    let localization: AppLocalization
    let professionalName: String
    var toasts: ToastService?

    var body: some View {
        BookingPolicyView(
            editor: editor, localization: localization, professionalName: professionalName, startsAt: .noShows,
            toasts: toasts
        )
    }
}
