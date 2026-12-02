//
//  FittedPostName.swift
//  BelloHub
//

import SwiftUI

/// Her name, her @ or both in the post's footer, beside the mark: as large as fits whole in the room the mark leaves.
/// A name may take two lines; an @ never breaks, and reads left to right in every language ("@name", never "name@").
struct FittedPostName: View {
    let lines: [String]
    let color: Color
    let height: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let size = PostTextFit.size(
                for: lines.joined(separator: "\n"), in: CGSize(width: proxy.size.width, height: height),
                sizes: PostTypography.footerSizes, maxLines: lines.count + 1, font: PostTypography.measuredText
            )
            VStack(alignment: .leading, spacing: 0) {
                ForEach(lines, id: \.self) { line in
                    Text(verbatim: line.hasPrefix("@") ? BidiIsolate.wrapLeftToRight(line) : line)
                        .font(PostTypography.text(size))
                        .foregroundStyle(color)
                        .multilineTextAlignment(.leading)
                        .minimumScaleFactor(0.4)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .leading)
        }
        .frame(height: height)
    }
}
