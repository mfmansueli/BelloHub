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
/// Control and Switch Control work as in Settings. Title and value share the line only while both fit on it whole;
/// otherwise the value goes under the title (`LabelValueLayout`, ROW-1): "Fuso horário do negócio" beside a long
/// time zone wrapped both, and a fixed "stack at accessibility sizes" rule missed the default size.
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
    /// Off for choices that need a short line under their words: a picker's option keeps one line in the system
    /// menu, so the caller passes toggles whose two texts become the item's title and subtitle (services E2, FD-58).
    var wrapsInPicker = true
    @ViewBuilder var options: Options

    @Environment(\.locale) private var locale

    var body: some View {
        Menu {
            if wrapsInPicker {
                Picker(selection: $selection) { options } label: { Text(title.localized(in: locale)) }
            } else {
                options
            }
        } label: {
            HStack(spacing: Spacing.row) {
                // Each part reads without " · " or isolate marks too: the row's own label is joined from them, but
                // VoiceOver still reaches the two texts one by one (the audit's label sweep reads them).
                Group {
                    if showsTitle {
                        LabelValueLayout {
                            Text(spoken: title, locale: locale).font(titleFont).foregroundStyle(titleColor)
                                .fixedSize(horizontal: false, vertical: true)
                            valueText
                        }
                    } else {
                        valueText
                    }
                }
                // A menu label centers a wrapped line by default; the title's second line starts under its first.
                .multilineTextAlignment(.leading)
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

    /// Leading alignment is right in both arrangements: beside the title the value is one line.
    private var valueText: some View {
        Text(spoken: value, locale: locale).font(showsTitle ? Typography.body : Typography.bodyStrong)
            .foregroundStyle(showsTitle ? Palette.roseText : Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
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
