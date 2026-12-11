//
//  ThingPreview.swift
//  BelloHub
//

import SwiftUI

/// "On the record it looks like this:" at the top of a thing's sheet (MR-C4, MR-C10): the thing's name and its
/// suggestions as she will tap them on the record, plus "Write" when she can also type. It follows every change in
/// the sheet at once (a new word, a new order, an archived one leaving), so the sheet shows the result instead of
/// explaining it. Read as one element.
struct ThingPreview: View {
    let name: String
    let words: [String]
    /// A written thing: the record also offers to type.
    var offersWriting = true

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("fieldEditor.preview.leadIn")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(verbatim: name.isEmpty ? " " : name)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                if !words.isEmpty || offersWriting {
                    FlowLayout {
                        ForEach(words, id: \.self) { word in chip(Text(verbatim: word)) }
                        if offersWriting { chip(Text("recordTemplate.kind.text")) }
                    }
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard()
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("fieldEditor.preview")
    }

    /// A chip as the record draws it; here it only shows.
    private func chip(_ text: Text) -> some View {
        Button {} label: { text }
            .buttonStyle(.belloChip(selected: false))
            .allowsHitTesting(false)
    }
}

#Preview {
    ThingPreview(name: "Skin type", words: ["Oily", "Dry", "Combination", "Sensitive"], offersWriting: false)
        .padding()
}
