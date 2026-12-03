//
//  VisitBottomBar.swift
//  BelloHub
//

import SwiftUI

/// The floating bar of the visit form (D163, R5): how much is filled with the next empty field, and Finalize. The
/// orange is on Next until everything is filled, then on Finalize. Finalize always works: what her template still
/// needs turns the left side amber with how many are missing, and takes her there. At the large text sizes the two
/// stack.
struct VisitBottomBar: View {
    let line: VisitLine
    /// The name of the entry Next opens; nil when nothing else is empty.
    let nextName: String?
    let missingName: String?
    let isFinalized: Bool
    let isFinalizing: Bool
    let onNext: () -> Void
    let onMissing: () -> Void
    let onFinalize: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    private var missingCount: Int { line.missing.count }
    /// While something is empty and nothing is missing, the orange is on Next.
    private var leads: Bool { nextName != nil && missingCount == 0 && !isFinalized }

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: Spacing.sm) { parts }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Spacing.sm) { parts }
                    VStack(spacing: Spacing.sm) { parts }
                }
            }
        }
        .padding(Spacing.sm)
        .background(Palette.surface, in: shape)
        .overlay { shape.strokeBorder(Palette.roundEdge, lineWidth: 1) }
        .environment(\.isOnMist, false)
        .padding(.horizontal, Spacing.row)
        .padding(.vertical, Spacing.sm)
        .fixedSize(horizontal: false, vertical: true)
        .motionBar()
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Radius.dock, style: .continuous) }

    @ViewBuilder
    private var parts: some View {
        left
        finalize
    }

    // MARK: - Left

    @ViewBuilder
    private var left: some View {
        if missingCount > 0, let missingName {
            Button(action: onMissing) {
                label(top: missingWords, name: missingName)
                    .foregroundStyle(Palette.amberText)
            }
            .buttonStyle(.belloSecondary)
            .accessibilityLabel(Text(verbatim: SpokenLabel.join([missingWords, missingName], locale: locale)))
            .accessibilityIdentifier("visitForm.nextField")
        } else if let nextName, leads {
            Button(action: onNext) { nextLabel(nextName).foregroundStyle(Palette.onAction) }
                .buttonStyle(.belloPrimary)
                .accessibilityLabel(Text(verbatim: spokenNext(nextName)))
                .accessibilityIdentifier("visitForm.nextField")
        } else if let nextName {
            Button(action: onNext) { nextLabel(nextName) }
                .buttonStyle(.belloSecondary)
                .accessibilityLabel(Text(verbatim: spokenNext(nextName)))
                .accessibilityIdentifier("visitForm.nextField")
        } else {
            HStack(spacing: Spacing.sm) {
                FillRing(filled: line.filled, total: line.total)
                if line.isAllFilled { Text("visitForm.bar.allFilled").font(Typography.metaStrong) }
            }
            .foregroundStyle(Palette.ink2)
            .padding(.horizontal, Spacing.row)
            .frame(maxWidth: .infinity, minHeight: Spacing.gloveTarget)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: countWords))
            .accessibilityIdentifier("visitForm.filledCount")
        }
    }

    private func nextLabel(_ name: String) -> some View {
        HStack(spacing: Spacing.sm) {
            if dynamicTypeSize.isAccessibilitySize {
                label(top: "\(line.filled)/\(line.total) · \(nextWord)", name: name)
            } else {
                FillRing(filled: line.filled, total: line.total)
                label(top: nextWord, name: name)
                Image(icon: .moveDown).iconFont(16, weight: .semibold).accessibilityHidden(true)
            }
        }
    }

    private func label(top: String, name: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: top).font(Typography.footnote)
            Text(verbatim: name).font(Typography.metaStrong)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Finalize

    @ViewBuilder
    private var finalize: some View {
        let button = Button(action: onFinalize) {
            Text(isFinalized ? "visitForm.saveChanges" : "visitForm.finalizeShort")
        }
        // The spinner is for her own finalize; a tap while a draft or a photo still saves waits for that save.
        .buttonLoading(isFinalizing)
        .accessibilityIdentifier("treatmentFlow.form.saveButton")
        if leads {
            button.buttonStyle(.belloSecondary)
        } else {
            button.buttonStyle(.belloPrimary)
        }
    }

    // MARK: - Words

    private var nextWord: String { LocalizedStringResource("visitForm.bar.next").resolved(in: locale) }

    private var missingWords: String {
        LocalizedStringResource("visitForm.bar.missing", defaultValue: "\(missingCount) missing").resolved(in: locale)
    }

    private var countWords: String {
        LocalizedStringResource("visitForm.bar.count", defaultValue: "\(line.filled) of \(line.total) filled")
            .resolved(in: locale)
    }

    private func spokenNext(_ name: String) -> String {
        SpokenLabel.join([countWords, nextWord, name], locale: locale)
    }
}
