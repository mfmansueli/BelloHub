//
//  MenuRow.swift
//  BelloHub
//

import SwiftUI

/// A native menu picker whose whole row is the button: the title, the chosen value and the up-down chevrons. The
/// system's `.menu` picker draws a 34 pt capsule at the end of the row, and only the capsule answers (F2-09, F2-16);
/// here the row answers in at least `minHeight` (56 pt by default, the glove size of the treatment flow and the
/// height of a card row), and the choices are still the system's menu with its check mark, so VoiceOver, Voice
/// Control and Switch Control work as in Settings. At the accessibility text sizes the value moves under the title.
///
/// VoiceOver and Voice Control read the title and then the value as shown ("Lock after, 1 minute"), so the spoken
/// name contains every word on the row (WCAG 2.5.3, F2-18). With `showsTitle` off the row draws only the value:
/// a form row that shows its label beside it (`LabeledFieldRow`) or a card that carries its own title.
struct MenuRow<Selection: Hashable, Options: View>: View {
    let title: Text
    @Binding var selection: Selection
    /// The chosen option as the row shows it.
    let value: Text
    var showsTitle = true
    var titleFont = Typography.bodyStrong
    var titleColor = Palette.ink
    var minHeight: CGFloat = 56
    @ViewBuilder var options: Options

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Menu {
            Picker(selection: $selection) { options } label: { title }
        } label: {
            HStack(spacing: Spacing.row) {
                let layout = dynamicTypeSize.isAccessibilitySize || !showsTitle
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xxs))
                    : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.row))
                layout {
                    if showsTitle {
                        title.font(titleFont).foregroundStyle(titleColor)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    value.font(showsTitle ? Typography.body : Typography.bodyStrong)
                        .foregroundStyle(showsTitle ? Palette.roseText : Palette.ink)
                        .multilineTextAlignment(showsTitle && !dynamicTypeSize.isAccessibilitySize ? .trailing : .leading)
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
        .accessibilityLabel(title + Text(verbatim: ", ") + value)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var minutes = 15
    VStack {
        MenuRow(title: Text(verbatim: "Buffer between clients"), selection: $minutes,
                value: Text(verbatim: "\(minutes) min")) {
            ForEach([0, 5, 10, 15, 30], id: \.self) { Text(verbatim: "\($0) min").tag($0) }
        }
        MenuRow(title: Text(verbatim: "Duration"), selection: $minutes, value: Text(verbatim: "\(minutes) min"),
                showsTitle: false) {
            ForEach([0, 5, 10, 15, 30], id: \.self) { Text(verbatim: "\($0) min").tag($0) }
        }
    }
    .padding()
    .background(Palette.bg)
}
#endif
