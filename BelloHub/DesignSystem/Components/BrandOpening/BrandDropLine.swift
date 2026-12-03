//
//  BrandDropLine.swift
//  BelloHub
//

import CoreGraphics

/// The centre line of the icon's "b" (down the stem, round the foot, up the bowl and back to the stem) and how wide the
/// letter is at each point, in the icon's own 1024 square. The drop runs along it. Measured from `BrandMarkFront` by
/// design/brand/icon-animation (D165): change it only together with the icon.
enum BrandDropLine {
    struct Point: Equatable {
        let center: CGPoint
        /// Half the letter's width there.
        let radius: CGFloat
        /// How much of the whole line lies before this point, from 0 to 1.
        let share: CGFloat
    }

    static let points: [Point] = {
        let centers = samples.map { CGPoint(x: $0[0], y: $0[1]) }
        var lengths: [CGFloat] = [0]
        for (from, to) in zip(centers, centers.dropFirst()) {
            lengths.append(lengths[lengths.count - 1] + hypot(to.x - from.x, to.y - from.y))
        }
        let total = lengths[lengths.count - 1]
        return samples.indices.map { index in
            Point(center: centers[index], radius: CGFloat(samples[index][2]), share: lengths[index] / total)
        }
    }()

    /// Where the head of the drop is when it has run `share` of the line.
    static func head(at share: CGFloat) -> (center: CGPoint, index: Int) {
        let index = max(0, points.lastIndex { $0.share <= share } ?? 0)
        guard index + 1 < points.count else { return (points[index].center, index) }
        let from = points[index], to = points[index + 1]
        let part = min(max((share - from.share) / max(to.share - from.share, .ulpOfOne), 0), 1)
        let center = CGPoint(
            x: from.center.x + (to.center.x - from.center.x) * part,
            y: from.center.y + (to.center.y - from.center.y) * part
        )
        return (center, index)
    }

    // x, y, radius.
    private static let samples: [[Int]] = [
        [374, 152, 42], [372, 161, 50], [368, 173, 58], [364, 188, 66], [361, 204, 73], [358, 220, 78],
        [358, 238, 81], [358, 256, 81], [359, 276, 80], [360, 296, 78], [362, 317, 76], [362, 337, 74],
        [363, 357, 72], [363, 378, 71], [363, 398, 70], [363, 419, 69], [363, 440, 69], [363, 461, 70],
        [363, 482, 70], [363, 503, 71], [362, 523, 72], [362, 543, 73], [362, 563, 74], [361, 582, 76],
        [360, 602, 77], [360, 620, 78], [359, 638, 80], [359, 656, 81], [359, 673, 82], [358, 689, 83],
        [358, 705, 84], [359, 720, 84], [360, 735, 84], [362, 749, 84], [364, 762, 82], [367, 775, 80],
        [371, 787, 76], [376, 798, 72], [382, 809, 67], [390, 819, 62], [399, 829, 56], [408, 838, 51],
        [419, 845, 46], [430, 852, 42], [443, 858, 39], [456, 862, 36], [471, 866, 33], [486, 869, 31],
        [500, 871, 29], [514, 873, 27], [529, 874, 25], [543, 874, 24], [557, 873, 23], [571, 872, 23],
        [585, 869, 23], [599, 866, 24], [613, 861, 26], [627, 856, 28], [640, 849, 30], [652, 841, 32],
        [663, 832, 35], [674, 822, 37], [684, 811, 39], [694, 799, 41], [702, 786, 43], [709, 772, 45],
        [716, 758, 46], [722, 743, 48], [727, 727, 49], [731, 711, 50], [734, 695, 51], [737, 679, 52],
        [739, 663, 53], [740, 646, 54], [740, 629, 54], [740, 612, 54], [739, 596, 54], [737, 579, 53],
        [734, 562, 53], [731, 546, 53], [726, 530, 54], [720, 514, 54], [713, 499, 55], [705, 484, 56],
        [697, 470, 58], [687, 458, 59], [677, 447, 60], [666, 438, 60], [654, 430, 59], [642, 424, 57],
        [630, 418, 54], [618, 414, 50], [606, 411, 46], [595, 409, 43], [583, 408, 39], [571, 408, 36],
        [560, 409, 34], [549, 410, 31], [538, 413, 29], [527, 416, 26], [517, 420, 24], [507, 424, 22],
        [498, 428, 20], [489, 433, 18], [481, 439, 17], [474, 445, 15], [467, 451, 13], [460, 456, 11],
        [454, 460, 10], [448, 464, 11], [443, 468, 11], [437, 471, 11], [432, 474, 11], [426, 477, 11],
        [419, 479, 11], [413, 481, 11], [407, 482, 11], [403, 484, 11], [402, 484, 11]
    ]
}
