//
//  FieldHeader.swift
//  BelloHub
//

import SwiftUI

/// The small heading over a field or a group of choices in a form (D139a "field label" level): `metaStrong` `ink2`, a
/// heading for VoiceOver, with an optional end (Clear, Select all, a menu) that shares the line only while both fit
/// whole and goes under the title otherwise (`LabelValueLayout`, ROW-1). The same level as `SegmentedChoiceRow`'s
/// `.label` title, so a field's name looks the same over a text field, a date or segments.
struct FieldHeader<Trailing: View>: View {
    let title: Text
    /// On the title, for the UI tests.
    var identifier: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        LabelValueLayout(spacing: Spacing.sm, lineSpacing: Spacing.xxs) {
            title
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier(identifier ?? "")
            trailing
        }
    }
}

extension FieldHeader where Trailing == EmptyView {
    init(_ title: LocalizedStringKey) {
        self.init(title: Text(title)) { EmptyView() }
    }
}

extension FieldHeader {
    init(_ title: LocalizedStringKey, identifier: String? = nil, @ViewBuilder trailing: () -> Trailing) {
        self.init(title: Text(title), identifier: identifier, trailing: trailing)
    }
}
