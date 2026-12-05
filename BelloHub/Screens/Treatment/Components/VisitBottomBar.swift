//
//  VisitBottomBar.swift
//  BelloHub
//

import SwiftUI

/// The floating bar of the visit form (D163, R5; D172): how much is filled with the next empty field, and Finalize. The
/// orange is on Next until everything is filled, then on Finalize. Finalize always works: what her template still
/// needs turns the left side amber, with the ring and how many are missing, and takes her there; Finalize stays quiet
/// until that is filled (board 16, "Faltam campos"). The two share one row: the colored one is the wider, the name of
/// the next field may take more lines, the arrow (or "All filled") gives way to the words, and the two stack only
/// before a word would break, and always at the accessibility sizes. A record already finalized has only "Save
/// changes", full width (canvas registrar-compacto-2026-12).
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
    /// What her template still needs, once she tried to finalize: the amber takes the left side.
    private var isMissing: Bool { missingCount > 0 && missingName != nil }
    /// The left side is the colored, wider one: orange Next, or amber Missing. Finalize is then quiet.
    private var leftLeads: Bool { leads || isMissing }

    var body: some View {
        FloatingDock {
            if isFinalized {
                finalize
            } else if dynamicTypeSize.isAccessibilitySize {
                stacked
            } else {
                ViewThatFits(in: .horizontal) {
                    sideBySide(showsArrow: true)
                    sideBySide(showsArrow: false)
                    stacked
                }
            }
        }
    }

    /// The quiet one keeps the width of its words and the orange one takes the rest. Without the arrow, the count
    /// alone stands for "All filled" when the words do not fit beside Finalize.
    private func sideBySide(showsArrow: Bool) -> some View {
        HStack(spacing: Spacing.sm) {
            left(showsArrow: showsArrow).fixedSize(horizontal: !leftLeads, vertical: false)
            finalize.fixedSize(horizontal: leftLeads, vertical: false)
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
                ringLabel(top: missingWords, name: missingName, showsArrow: showsArrow)
                    .foregroundStyle(Palette.amberText)
            }
                .buttonStyle(.belloAttention)
                .accessibilityLabel(Text(verbatim: SpokenLabel.join(
                    [countWords, missingWords, missingName], locale: locale
                )))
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
                if line.isAllFilled, showsArrow { Text("visitForm.bar.allFilled").font(Typography.metaStrong) }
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
        ringLabel(top: nextWord, name: name, showsArrow: showsArrow)
    }

    /// The ring, what it is ("Next", "2 missing") over the field's name, and the arrow that takes her there.
    private func ringLabel(top: String, name: String, showsArrow: Bool) -> some View {
        HStack(spacing: Spacing.sm) {
            if dynamicTypeSize.isAccessibilitySize {
                // Shown "0/13 · Next", read like the button's own name: "0 of 13 filled, Next".
                label(top: "\(line.filled)/\(line.total) · \(top)", spokenTop: [countWords, top], name: name)
            } else {
                FillRing(filled: line.filled, total: line.total)
                label(top: top, name: name, idealWidth: leftLeads ? widestWord(of: name, top: top) : nil)
                if showsArrow {
                    Image(icon: .moveDown).iconFont(16, weight: .semibold).accessibilityHidden(true)
                }
            }
        }
    }

    private func label(
        top: String, spokenTop: [String?]? = nil, name: String, idealWidth: CGFloat? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: top, spokenAs: spokenTop ?? [top], locale: locale).font(Typography.footnote)
            Text(verbatim: name).font(Typography.metaStrong)
        }
        .multilineTextAlignment(.leading)
        .frame(idealWidth: idealWidth, maxWidth: .infinity, alignment: .leading)
    }

    /// The narrowest the words may be: the longest word of the field's name, or the words above it, on one line.
    private func widestWord(of name: String, top: String) -> CGFloat {
        max(
            Typography.metaStrong.widestWord(
                of: WordFitLayout.words(of: name), at: dynamicTypeSize, legibilityWeight: legibilityWeight
            ),
            Typography.footnote.widestWord(
                of: WordFitLayout.words(of: top), at: dynamicTypeSize, legibilityWeight: legibilityWeight
            )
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
        if leftLeads, !isFinalized {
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
