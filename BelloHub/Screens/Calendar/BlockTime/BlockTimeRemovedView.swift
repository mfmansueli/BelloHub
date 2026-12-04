//
//  BlockTimeRemovedView.swift
//  BelloHub
//

import SwiftUI

/// What the Block time sheet shows once a block is removed (edit mode): the time can be booked again.
struct BlockTimeRemovedView: View {
    let onDone: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                SuccessSeal(size: 72).padding(.top, Spacing.lg).announcesScreen("blockTime.removed.title")
                Text("blockTime.removed.title")
                    .font(Typography.title).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("blockTime.removed")
                Text("calendar.block.remove.message").font(Typography.body).foregroundStyle(Palette.ink2)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FloatingDock {
                Button(action: onDone) { Text("appointment.done") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("blockTime.removed.doneButton")
            }
        }
    }
}

#if DEBUG
#Preview {
    BlockTimeRemovedView {}.onClientMist(nil)
}
#endif
