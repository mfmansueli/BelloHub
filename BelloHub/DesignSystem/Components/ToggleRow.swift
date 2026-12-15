//
//  ToggleRow.swift
//  BelloHub
//

import SwiftUI

/// A row with a title, an optional line under it and the system switch. One native `Toggle` whose label is the words,
/// tinted sage, so VoiceOver, Switch Control and the audits meet one switch for the whole row, named by what it shows.
struct ToggleRow: View {
    let title: String
    var subtitle: String?
    @Binding var isOn: Bool
    var identifier: String?
    /// The title as VoiceOver and braille read it, when it differs from what is shown: a title built from a catalog
    /// string with arguments keeps its bidi isolates on screen, and the caller passes it without them.
    var spokenTitle: String?
    /// The same for the line under it (the patch-test hours on the service form, AUD-2).
    var spokenSubtitle: String?
    /// The tile before the words, in its area's color, as in a settings list (the Apple Calendar switch). Hidden at the
    /// accessibility sizes, where the words need the width more than a decoration does.
    var tile: IconTile?
    /// A small preview just before the switch (her avatar on the booking page's photo row, MR-BB3); decoration, so
    /// hidden from VoiceOver and at the accessibility sizes, like the tile.
    var accessory: AnyView?
    /// False when the row sits in a card or a stack that already pads its content, so the words line up with what is
    /// above and under them instead of starting a second inset in.
    var insetsContent = true

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Toggle(isOn: $isOn) { label }
            .toggleStyle(Arrangement(stacked: dynamicTypeSize.isAccessibilitySize))
            .tint(Palette.sage)
            .padding(.horizontal, insetsContent ? Spacing.md : 0)
            .padding(.vertical, Spacing.sm)
            .frame(minHeight: 52)
            .accessibilityIdentifier(identifier ?? "")
    }

    private var label: some View {
        HStack(spacing: Spacing.row) {
            if let tile, !dynamicTypeSize.isAccessibilitySize { tile }
            words
            if let accessory, !dynamicTypeSize.isAccessibilitySize {
                Spacer(minLength: 0)
                accessory.accessibilityHidden(true)
            }
        }
    }

    /// Each line takes the height it needs: beside the switch a two-line line under the title was given one line's
    /// height and read as clipped text (Audit 2026-12-01, record fields and credentials).
    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            titleText
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle {
                subtitleText(subtitle).font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var titleText: Text {
        guard let spokenTitle else { return Text(verbatim: title) }
        return Text(verbatim: title).accessibilityLabel(Text(verbatim: spokenTitle))
    }

    private func subtitleText(_ subtitle: String) -> Text {
        guard let spokenSubtitle else { return Text(verbatim: subtitle) }
        return Text(verbatim: subtitle).accessibilityLabel(Text(verbatim: spokenSubtitle))
    }
}

extension ToggleRow {
    /// Beside the switch at the standard sizes; at the accessibility sizes the switch goes under the words, so a long
    /// title never breaks inside a word beside it (D139m). Only the arrangement changes with the text size, never the
    /// views: the same words and the same switch grow in place.
    ///
    /// What did not work, each caught by an audit: swapping the switch with its words inside for a stack of the two
    /// showed a new copy of the words when the text grew, read as text that does not scale (MoreAudit 2026-12-03, the
    /// field sheet); words hidden beside a switch named by them had the words measured against the switch's own frame,
    /// read as clipped (Audit 2026-12-01, credentials); an `accessibilityRepresentation` switch over the row reported a
    /// frame that is not the row's, so every row read as clipped and taps at AX5 missed the switch (Audit 2026-12-04).
    /// Here the element is the `Toggle` itself, framed by what it draws.
    private struct Arrangement: ToggleStyle {
        let stacked: Bool

        func makeBody(configuration: Configuration) -> some View {
            let layout = stacked
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
                : AnyLayout(HStackLayout(spacing: Spacing.row))
            layout {
                configuration.label
                    .frame(maxWidth: .infinity, alignment: .leading)
                // The system switch itself, not this style again.
                Toggle(isOn: configuration.$isOn) { EmptyView() }
                    .labelsHidden()
                    .toggleStyle(.switch)
            }
            .accessibilityElement(children: .combine)
        }
    }
}
