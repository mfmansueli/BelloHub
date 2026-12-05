//
//  NoticeStack.swift
//  BelloHub
//

import SwiftUI

/// Several notices in one place, one at a time (D126, DESIGN.md "Notice levels"): the first (the caller orders them by
/// priority) and, under it, a quiet "3 notices" line that opens the rest; "Show less" closes them again. A resolved
/// notice simply leaves the array. With one notice it is that notice alone; with none, nothing. With `showsCountAtEnd`
/// (Home, D162) the first notice and a round "+2" share one line; the line under it stays at the accessibility sizes,
/// where the notice needs the whole width.
struct NoticeStack<Notice: Identifiable, Row: View>: View {
    let notices: [Notice]
    /// The stack's identifier: the count line is `<identifier>.more`.
    let identifier: String
    var showsCountAtEnd = false
    @ViewBuilder let row: (Notice) -> Row

    @State private var isExpanded = false
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var countIsAtEnd: Bool { showsCountAtEnd && !isExpanded && !dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(NoticeStackRules.shown(notices, isExpanded: isExpanded)) { notice in
                HStack(spacing: Spacing.sm) {
                    row(notice)
                    if countIsAtEnd, NoticeStackRules.offersToggle(count: notices.count) { count }
                }
                .transition(.opacity)
            }
            if !countIsAtEnd, NoticeStackRules.offersToggle(count: notices.count) { toggle }
        }
        .motionSettle(isExpanded)
        .onChange(of: notices.count) { _, count in
            if !NoticeStackRules.offersToggle(count: count) { isExpanded = false }
        }
    }

    /// "+2": how many wait behind the first.
    private var count: some View {
        Button { isExpanded = true } label: {
            Text(verbatim: "+\((notices.count - 1).formatted(.number.locale(locale)))")
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, Spacing.sm)
                .frame(minWidth: 32, minHeight: 32)
                .background(Palette.roundFill, in: Capsule())
                .overlay { Capsule().strokeBorder(Palette.roundEdge, lineWidth: 1) }
                .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityLabel(Text(verbatim: toggleTitle))
        .accessibilityIdentifier("\(identifier).more")
    }

    private var toggle: some View {
        Button { isExpanded.toggle() } label: {
            HStack(spacing: Spacing.xs) {
                Text(verbatim: toggleTitle)
                    .font(Typography.footnoteStrong)
                    .fixedSize(horizontal: false, vertical: true)
                Image(icon: .chevronDown)
                    .font(Typography.footnote)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Palette.ink2)
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("\(identifier).more")
    }

    private var toggleTitle: String {
        isExpanded
            ? LocalizedStringResource("noticeStack.fewer").resolved(in: locale)
            : LocalizedStringResource("noticeStack.more", defaultValue: "\(notices.count) notices").resolved(in: locale)
    }
}
