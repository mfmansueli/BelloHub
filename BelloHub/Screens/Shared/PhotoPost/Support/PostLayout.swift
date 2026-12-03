//
//  PostLayout.swift
//  BelloHub
//

import CoreGraphics

/// Where everything sits in one picture of a post, in pixels of its canvas (D143j, the approved canvas). Pure: the
/// canvas view only draws these frames, the brush only reads them, and the tests measure them. Right to left, the whole
/// picture is mirrored, so "before" stays where reading starts.
struct PostLayout: Equatable {
    /// One photo's place.
    struct Slot: Equatable {
        /// Which of the post's photos.
        let photo: Int
        /// The box the photo fills.
        var frame: CGRect
        /// The part of the box that shows: half of it in Split, all of it elsewhere.
        var clip: CGRect
        var labelAtTop = false
        /// The label sits in the corner where reading ends (the "after" of Split).
        var labelAtEnd = false
        var rounds = Rounding.all
    }

    enum Rounding: Equatable {
        case all
        case left
        case right
    }

    let size: CGSize
    /// Empty (zero) when there is no procedure name to show.
    var title: CGRect
    var slots: [Slot]
    var footer: CGRect
    /// The x of Split's line.
    var dividerX: CGFloat?

    // MARK: - Building

    /// How many pictures a template makes: a carousel is two, everything else one.
    static func pageCount(_ template: PostTemplate) -> Int {
        template == .carousel ? 2 : 1
    }

    static func make(
        _ template: PostTemplate, format: PostFormat, photoCount: Int, page: Int = 0, hasTitle: Bool = true,
        isRightToLeft: Bool = false
    ) -> PostLayout {
        let size = format.size
        let margin = PostMetrics.margin
        let width = size.width - 2 * margin
        let titleHeight = hasTitle ? titleHeight(template, format: format) : 0
        // The networks draw her picture and name over the first part of a story.
        let start = format == .story ? PostMetrics.storyTop : margin
        let top = start + titleHeight
        let footer = CGRect(x: margin, y: size.height - PostMetrics.footer, width: width, height: PostMetrics.footer)
        let area = CGRect(x: margin, y: top, width: width, height: footer.minY - top)
        var layout = PostLayout(
            size: size,
            title: hasTitle ? CGRect(x: margin, y: start, width: width, height: titleHeight) : .zero,
            slots: slots(template, format: format, photoCount: photoCount, page: page, area: area), footer: footer,
            dividerX: template == .split && photoCount > 1 ? area.midX : nil
        )
        if isRightToLeft { layout.mirror() }
        return layout
    }

    // MARK: - Private

    private static func titleHeight(_ template: PostTemplate, format: PostFormat) -> CGFloat {
        // A slide is mostly its photo.
        if template == .carousel { return 150 }
        return switch format {
        case .feed: 232
        case .story: 252
        case .square: 180
        }
    }

    private static func slots(
        _ template: PostTemplate, format: PostFormat, photoCount: Int, page: Int, area: CGRect
    ) -> [Slot] {
        guard photoCount > 1 else { return photoCount == 1 ? [Slot(photo: 0, frame: area, clip: area)] : [] }
        switch template {
        case .sideBySide, .dark:
            return grid(area, rows: [2]).prefix(photoCount).enumerated().map { Slot(photo: $0, frame: $1, clip: $1) }
        case .story:
            // Stacked only where the picture is tall: in Square and Feed two wide strips cut most of each photo.
            return grid(area, rows: format == .story ? [1, 1] : [2])
                .enumerated().map { Slot(photo: $0, frame: $1, clip: $1) }
        case .carousel:
            return [Slot(photo: page, frame: area, clip: area)]
        case .split:
            let (first, second) = area.divided(atDistance: area.width / 2, from: .minXEdge)
            return [
                Slot(photo: 0, frame: area, clip: first, labelAtTop: true, rounds: .left),
                Slot(photo: 1, frame: area, clip: second, labelAtTop: true, labelAtEnd: true, rounds: .right)
            ]
        case .progress:
            return grid(area, rows: progressRows(photoCount, format: format))
                .enumerated().map { Slot(photo: $0, frame: $1, clip: $1) }
        }
    }

    /// Two by two. Three photos stack in a story, stand side by side in a square (a wide last one showed a quarter of
    /// its photo there, D143p) and end with a wide last one in the feed.
    private static func progressRows(_ count: Int, format: PostFormat) -> [Int] {
        switch (count, format) {
        case (2, .story): [1, 1]
        case (2, _): [2]
        case (3, .story): [1, 1, 1]
        case (3, .square): [3]
        case (3, .feed): [2, 1]
        default: [2, 2]
        }
    }

    private static func grid(_ area: CGRect, rows: [Int]) -> [CGRect] {
        let gap = PostMetrics.gap
        let height = (area.height - gap * CGFloat(rows.count - 1)) / CGFloat(rows.count)
        return rows.enumerated().flatMap { row, columns -> [CGRect] in
            let width = (area.width - gap * CGFloat(columns - 1)) / CGFloat(columns)
            return (0..<columns).map { column in
                CGRect(
                    x: area.minX + CGFloat(column) * (width + gap), y: area.minY + CGFloat(row) * (height + gap),
                    width: width, height: height
                )
            }
        }
    }

    /// Title and footer span the width, so only the photos and the line move.
    private mutating func mirror() {
        let width = size.width
        slots = slots.map { slot in
            var mirrored = slot
            mirrored.frame.origin.x = width - slot.frame.maxX
            mirrored.clip.origin.x = width - slot.clip.maxX
            switch slot.rounds {
            case .left: mirrored.rounds = .right
            case .right: mirrored.rounds = .left
            case .all: break
            }
            return mirrored
        }
        dividerX = dividerX.map { width - $0 }
    }
}
