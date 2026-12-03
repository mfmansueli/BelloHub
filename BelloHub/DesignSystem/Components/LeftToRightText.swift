//
//  LeftToRightText.swift
//  BelloHub
//

import SwiftUI

/// A phone number or an address people can select: always left to right, also in Arabic, with no hidden marks in the
/// text. The marks of `BidiIsolate` would travel with a copy and reach whatever she pastes it into, so here the view
/// sets the direction instead.
struct LeftToRightText: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(verbatim: text)
            .writingDirection(strategy: .layoutBased)
            .environment(\.layoutDirection, .leftToRight)
            .textSelection(.enabled)
    }
}

#Preview {
    LeftToRightText("+55 11 98765 4321")
        .padding()
        .environment(\.layoutDirection, .rightToLeft)
}
