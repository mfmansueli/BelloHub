//
//  VisitBottomBar.swift
//  BelloHub
//

import SwiftUI

/// The floating bar of the visit form (D163, R5): how much is filled with the next empty field, and Finalize. The
/// orange is on Next until everything is filled, then on Finalize. Finalize always works: what her template still
/// needs turns the left side amber with how many are missing, and takes her there. Side by side the orange one is the
/// wider; the name of the next field may take more lines, its arrow gives way to the words, and the two stack before
/// any word would break. At the accessibility sizes they always stack.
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
    @Environment(\.legibilityWeight) private var legibilityWeight
    @Environment(\.locale) private var locale

    private var missingCount: Int { line.missing.count }
    /// While something is empty and nothing is missing, the orange is on Next.
    private var leads: Bool { nextName != nil && missingCount == 0 && !isFinalized }

    var body: some View {
        FloatingDock {
            if dynamicTypeSize.isAccessibilitySize {
                stacked
            } else {
                ViewThatFits(in: .horizontal) {
                    sideBySide(showsArrow: true)
                    if leads { sideBySide(showsArrow: false) }
                    stacked
                }
            }
        }
    }

    /// The quiet one keeps the width of its words and the orange one takes the rest.
    private func sideBySide(showsArrow: Bool) -> some View {
        HStack(spacing: Spacing.sm) {
            left(showsArrow: showsArrow).fixedSize(horizontal: !leads, vertical: false)
            finalize.fixedSize(horizontal: leads, vertical: false)
        }
    }

    private var stacked: some View {
        VStack(spacing: Spacing.sm) {
            left(showsArrow: true)
            finalize
        }
    }

    // MARK: - Left

    @ViewBuilder
    private func left(showsArrow: Bool) -> some View {
        if missingCount > 0, let missingName {
            Button(action: onMissing) {
                label(top: missingWords, name: missingName)
                    .foregroundStyle(Palette.amberText)
            }
            .buttonStyle(.belloSecondary)
            .accessibilityLabel(Text(verbatim: SpokenLabel.join([missingWords, missingName], locale: locale)))
            .accessibilityIdentifier("visitForm.nextField")
        } else if let nextName, leads {
            Button(action: onNext) {
                nextLabel(nextName, showsArrow: showsArrow).foregroundStyle(Palette.onAction)
            }
                .buttonStyle(.belloPrimary)
                .accessibilityLabel(Text(verbatim: spokenNext(nextName)))
                .accessibilityIdentifier("visitForm.nextField")
        } else if let nextName {
            Button(action: onNext) { nextLabel(nextName, showsArrow: showsArrow) }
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

    private func nextLabel(_ name: String, showsArrow: Bool) -> some View {
        HStack(spacing: Spacing.sm) {
            if dynamicTypeSize.isAccessibilitySize {
                label(top: "\(line.filled)/\(line.total) · \(nextWord)", name: name)
            } else {
                FillRing(filled: line.filled, total: line.total)
                label(top: nextWord, name: name, idealWidth: leads ? widestWord(of: name) : nil)
                if showsArrow {
                    Image(icon: .moveDown).iconFont(16, weight: .semibold).accessibilityHidden(true)
                }
            }
        }
    }

    private func label(top: String, name: String, idealWidth: CGFloat? = nil) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: top).font(Typography.footnote)
            Text(verbatim: name).font(Typography.metaStrong)
        }
        .multilineTextAlignment(.leading)
        .frame(idealWidth: idealWidth, maxWidth: .infinity, alignment: .leading)
    }

    /// The narrowest the words of Next may be: the longest word of the field's name, or "Next" above it, on one line.
    private func widestWord(of name: String) -> CGFloat {
        max(
            Typography.metaStrong.widestWord(
                of: WordFitLayout.words(of: name), at: dynamicTypeSize, legibilityWeight: legibilityWeight
            ),
            Typography.footnote.widestWord(of: [nextWord], at: dynamicTypeSize, legibilityWeight: legibilityWeight)
        )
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
