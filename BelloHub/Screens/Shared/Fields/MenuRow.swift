//
//  MenuRow.swift
//  BelloHub
//

import SwiftUI

/// A native menu picker whose whole row is the button (in Screens/Shared, not the design system, because its spoken
/// name comes from `SpokenLabel` in Models): the title, the chosen value and the up-down chevrons. The
/// system's `.menu` picker draws a 34 pt capsule at the end of the row, and only the capsule answers (F2-09, F2-16);
/// here the row answers in at least `minHeight` (56 pt by default, the glove size of the treatment flow and the
/// height of a card row), and the choices are still the system's menu with its check mark, so VoiceOver, Voice
/// Control and Switch Control work as in Settings. At the accessibility text sizes the value moves under the title.
///
/// VoiceOver and Voice Control read the title and then the value as shown ("Lock after, 1 minute", joined by
/// `SpokenLabel`), so the spoken name contains every word on the row (WCAG 2.5.3, F2-18). With `showsTitle` off the
/// row draws only the value: a form row that shows its label beside it (`LabeledFieldRow`) or a card that carries its
/// own title.
struct MenuRow<Selection: Hashable, Options: View>: View {
    let title: LocalizedStringResource
    @Binding var selection: Selection
    /// The chosen option as the row shows it.
    let value: String
    var showsTitle = true
    var titleFont = Typography.bodyStrong
    var titleColor = Palette.ink
    var minHeight: CGFloat = 56
    @ViewBuilder var options: Options

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        Menu {
            Picker(selection: $selection) { options } label: { Text(title.localized(in: locale)) }
        } label: {
            HStack(spacing: Spacing.row) {
                let layout = dynamicTypeSize.isAccessibilitySize || !showsTitle
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xxs))
                    : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.row))
                layout {
                    // Each part reads without " · " or isolate marks too: the row's own label is joined from them,
                    // but VoiceOver still reaches the two texts one by one (the audit's label sweep reads them).
                    if showsTitle {
                        Text(spoken: title, locale: locale).font(titleFont).foregroundStyle(titleColor)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Text(spoken: value, locale: locale).font(showsTitle ? Typography.body : Typography.bodyStrong)
                        .foregroundStyle(showsTitle ? Palette.roseText : Palette.ink)
                        .multilineTextAlignment(trailsValue ? .trailing : .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(icon: .chevronUpDown)
                    .font(Typography.footnoteStrong)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(Text(verbatim: SpokenLabel.join([title.resolved(in: locale), value], locale: locale)))
    }

    /// The value sits at the trailing end beside its title; under it, or alone, it starts the line.
    private var trailsValue: Bool {
        showsTitle && !dynamicTypeSize.isAccessibilitySize
    }
}

#if DEBUG
#Preview {
    @Previewable @State var minutes = 15
    VStack {
        MenuRow(title: "bookingSettings.rules.buffer", selection: $minutes, value: "\(minutes) min") {
            ForEach([0, 5, 10, 15, 30], id: \.self) { Text(verbatim: "\($0) min").tag($0) }
        }
        MenuRow(title: "onb.service.duration", selection: $minutes, value: "\(minutes) min", showsTitle: false) {
            ForEach([0, 5, 10, 15, 30], id: \.self) { Text(verbatim: "\($0) min").tag($0) }
        }
    }
    .padding()
    .background(Palette.bg)
}
#endif
