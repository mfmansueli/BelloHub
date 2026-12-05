//
//  SavedHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of the Saved step (D163, S1): the seal, "Visit saved", what it was and for whom, and until when she can
/// still change it.
struct SavedHeader: View {
    let viewModel: TreatmentFlowViewModel

    @Environment(\.locale) private var locale

    private static let sealSize: CGFloat = 64

    var body: some View {
        VStack(spacing: Spacing.sm) {
            SuccessSeal(size: Self.sealSize).padding(.bottom, Spacing.sm)
            // The visit is saved: the one confirmation the clinical steps allow (docs/09-MOTION.md section 3.6), said
            // to VoiceOver as the screen opens; it never delays the rows below.
            Text("visitForm.saved.savedTitle").font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .announcesScreen("visitForm.saved.savedTitle")
            Text(spoken: what, locale: locale).font(Typography.body).foregroundStyle(Palette.ink)
            if let record = viewModel.savedRecord, !record.isDraft {
                Text(spoken: EditableUntilChip.words(
                    lockedAt: record.lockedAt, now: viewModel.now(), phoneClock: viewModel.phoneClock
                ), locale: locale)
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("treatmentFlow.saved.lock")
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    /// "Deep cleansing · Marina Costa".
    private var what: String {
        [viewModel.savedRecord?.serviceName ?? viewModel.serviceName, viewModel.client?.name]
            .compactMap { $0 }.filter { !$0.isEmpty }.map(BidiIsolate.wrap).joined(separator: " · ")
    }
}
