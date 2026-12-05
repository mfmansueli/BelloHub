//
//  PhotoCompareSheet.swift
//  BelloHub
//

import SwiftUI

/// Two photos she picked, from the same visit or from different ones, side by side or under a slider. Each side is
/// named by its kind and day, so a comparison across visits reads correctly. Full images are decrypted only here.
struct PhotoCompareSheet: View {
    let first: Photo
    let second: Photo
    let formatters: Formatters
    let load: (Photo) async -> PhotoData?
    /// Goes back to pick another two; nil where there are no others.
    var onChooseOthers: (() -> Void)?

    @State private var mode = BeforeAfterCompareView.Mode.sideBySide
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    SegmentedChoiceRow(
                        title: "recordHistory.compare.mode", selection: $mode,
                        options: BeforeAfterCompareView.Mode.allCases, label: { $0.title.resolved(in: locale) },
                        identifier: "photoCompare.mode", titleStyle: .menuOnly
                    )
                    Text(spoken: span, locale: locale)
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("photoCompare.span")
                    BeforeAfterCompareView(
                        pair: BeforeAfterPair(before: first, after: second), mode: mode, load: load,
                        leadingTitle: title(first), trailingTitle: title(second)
                    )
                    if let onChooseOthers {
                        Button {
                            dismiss()
                            onChooseOthers()
                        } label: {
                            Text("photoCompare.chooseOthers")
                        }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("photoCompare.chooseOthers")
                    }
                    FooterNote(text: "recordHistory.photos.private", icon: .lock)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("photoCompare.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    ToolbarConfirmButton { dismiss() }
                        .accessibilityIdentifier("photoCompare.done")
                }
            }
        }
    }

    /// "Aug 20 → Nov 12 · Days: 84".
    private var span: String {
        let days = PhotoComparisonRules.days(from: first, to: second, calendar: formatters.calendar)
        let (from, to) = (formatters.shortDate(first.takenAt), formatters.shortDate(second.takenAt))
        return LocalizedStringResource(
            "clientRecord.photos.firstLast.span", defaultValue: "\(from) → \(to) · Days: \(days)"
        ).resolved(in: locale)
    }

    private func title(_ photo: Photo) -> Text {
        Text(
            spoken: "\(photo.kind.title.resolved(in: locale)) · \(formatters.shortDate(photo.takenAt))", locale: locale
        )
    }
}
