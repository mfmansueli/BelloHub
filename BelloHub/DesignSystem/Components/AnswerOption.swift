//
//  AnswerOption.swift
//  BelloHub
//

import SwiftUI

/// One answer of a question, as the client's page shows it: its mark (a circle for one answer, a square for several)
/// and its words, in a white box; chosen, the box takes the selection fill and a ring in its ink. Reads as one element
/// ("Comfortable, selected").
struct AnswerOption: View {
    let title: String
    let kind: ChoiceMark.Kind
    let isOn: Bool
    var identifier: String?
    let action: () -> Void

    @Environment(\.motionPolicy) private var policy

    private static let border: CGFloat = 1.3
    private static let chosenBorder: CGFloat = 1.8

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.row) {
                ChoiceMark(kind: kind, isOn: isOn)
                Text(verbatim: title)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Spacing.md)
            .background(isOn ? Palette.selectionFill : Palette.surface, in: shape)
            .overlay {
                shape.strokeBorder(
                    isOn ? Palette.selectionInk : Palette.fieldBorder, lineWidth: isOn ? Self.chosenBorder : Self.border
                )
            }
            .contentShape(shape)
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: isOn)
        }
        .buttonStyle(ChoicePressStyle())
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier(identifier ?? "")
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.option, style: .continuous)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.sm) {
        AnswerOption(title: "Comfortable", kind: .one, isOn: true) {}
        AnswerOption(title: "A little tight", kind: .one, isOn: false) {}
        AnswerOption(title: "Forehead", kind: .any, isOn: true) {}
        AnswerOption(title: "Cheeks", kind: .any, isOn: false) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
