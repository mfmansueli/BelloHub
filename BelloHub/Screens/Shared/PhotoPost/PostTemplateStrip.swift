//
//  PostTemplateStrip.swift
//  BelloHub
//

import SwiftUI

/// The templates in a row, each with a small drawing of its own layout. It scrolls sideways, so a word is never cut,
/// and keeps the chosen one in sight.
struct PostTemplateStrip: View {
    let templates: [PostTemplate]
    let photoCount: Int
    let selected: PostTemplate
    let choose: (PostTemplate) -> Void

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: Spacing.row) {
                    ForEach(templates) { template in
                        PostTemplateButton(
                            template: template, photoCount: photoCount, isSelected: template == selected
                        ) {
                            choose(template)
                        }
                        .id(template)
                    }
                }
            }
            // A margin and not padding: the jump to the chosen one counts it, so its ring never touches the edge.
            .contentMargins(.horizontal, Spacing.gutter, for: .scrollContent)
            // Edge to edge, so the row leaves the screen at its sides and not at the gutter.
            .padding(.horizontal, -Spacing.gutter)
            .onChange(of: selected) { _, template in proxy.scrollTo(template, anchor: .center) }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("photoPost.template"))
        .accessibilityIdentifier("photoPost.templates")
    }
}
