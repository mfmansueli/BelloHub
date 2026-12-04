//
//  ToggleRow.swift
//  BelloHub
//

import SwiftUI

/// A row with a title, an optional line under it and the system switch. The switch is the native one, tinted sage,
/// so VoiceOver, Switch Control and Dynamic Type all behave as in Settings.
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
    /// False when the row sits in a card or a stack that already pads its content, so the words line up with what is
    /// above and under them instead of starting a second inset in.
    var insetsContent = true

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        row
            .tint(Palette.sage)
            .padding(.horizontal, insetsContent ? Spacing.md : 0)
            .padding(.vertical, Spacing.sm)
            .frame(minHeight: 52)
            .accessibilityIdentifier(identifier ?? "")
    }

    /// At the accessibility sizes the switch goes under the words, so a long title never breaks inside a word beside
    /// it (D139m). The same words and the same switch in both arrangements: swapping the switch with its words inside
    /// for a stack of the two showed a copy of the words when the text grew, and the Dynamic Type audit read it as text
    /// that does not scale (MoreAudit 2026-12-03, the field sheet).
    ///
    /// VoiceOver, Switch Control and the audits meet one switch for the whole row, named by the words: with the words
    /// as hidden texts beside an unlabeled switch, the audit measured them as clipped at AX5 although they show whole
    /// (Audit 2026-12-01, the credentials switch).
    private var row: some View {
        layout {
            if let tile, !dynamicTypeSize.isAccessibilitySize { tile }
            words
                .frame(maxWidth: .infinity, alignment: .leading)
            Toggle(isOn: $isOn) { EmptyView() }
                .labelsHidden()
        }
        .accessibilityRepresentation {
            Toggle(isOn: $isOn) { Text(verbatim: spokenWords) }
        }
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.row))
    }

    private var spokenWords: String {
        [spokenTitle ?? title, spokenSubtitle ?? subtitle].compactMap { $0 }.joined(separator: ", ")
    }

    /// Each line takes the height it needs: beside the switch a two-line line under the title was given one line's
    /// height and read as clipped text (Audit 2026-12-01, record fields and credentials).
    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: title)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle {
                Text(verbatim: subtitle).font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
