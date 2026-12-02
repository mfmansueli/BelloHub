//
//  FittedPostName.swift
//  BelloHub
//

import SwiftUI

/// Her name in the post's footer, beside the mark: as large as fits whole in the room the mark leaves.
struct FittedPostName: View {
    let name: String
    let color: Color
    let height: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let size = PostTextFit.size(
                for: name, in: CGSize(width: proxy.size.width, height: height),
                sizes: PostTypography.footerSizes, maxLines: 2, font: PostTypography.measuredText
            )
            Text(verbatim: name)
                .font(PostTypography.text(size))
                .foregroundStyle(color)
                .multilineTextAlignment(.leading)
                .minimumScaleFactor(0.4)
                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .leading)
        }
        .frame(height: height)
    }
}
