//
//  PrototypeScroll.swift
//  BelloHubUITests
//

import XCTest

/// The part of a screen that scrolls up and down, read from its tree. A scroll view says how many pages it has in its
/// scroll bar, whose frame is also the part that shows: the bars over the content are left out of it.
struct PrototypeScroll {
    let frame: CGRect
    /// How far down the content is, in percent; nil when the scroll view has no bar to say it.
    let progress: Int?
    private let pages: Int

    /// At most this far from the top, in points; nil when nothing says it.
    var above: CGFloat? {
        progress.map { CGFloat($0) / 100 * CGFloat(pages - 1) * frame.height }
    }

    /// Shorter ones are parts of a screen: a text view, the row of a wheel.
    private static let shortest: CGFloat = 180
    /// How iOS names a vertical scroll bar in the two languages of the prototype.
    private static let scrollBars = ["Barra de rolagem vertical", "Vertical scroll bar"]
    private static let scrollViews: [XCUIElement.ElementType] = [.scrollView, .collectionView, .table]

    /// Nil when nothing scrolls, or when dragging there would change something: the keyboard is up, or the photos of
    /// the viewer turn under the finger.
    init?(in tree: [PrototypeNode]) {
        guard let screen = tree.first(where: { $0.is(.window) })?.rect,
              !tree.contains(where: { $0.is(.keyboard) && $0.rect.height > 0 && $0.rect.minY < screen.maxY - 40 }),
              !tree.contains(where: { $0.identifier == "photoViewer.pages" }) else { return nil }
        let bars = tree.indices.filter { Self.pages(tree[$0]) != nil && tree[$0].rect.height >= Self.shortest }
        if bars.isEmpty {
            guard let view = Self.withoutBar(in: tree, screen: screen) else { return nil }
            frame = view
            progress = nil
            pages = 1
            return
        }
        let long = bars.filter { (Self.pages(tree[$0]) ?? 1) > 1 }
        guard let bar = long.max(by: { tree[$0].rect.height < tree[$1].rect.height }),
              let owner = tree[..<bar].last(where: { $0.depth < tree[bar].depth }) else { return nil }
        let seen = owner.rect.intersection(screen), span = tree[bar].rect
        frame = CGRect(x: seen.minX, y: span.minY, width: seen.width, height: span.height)
        progress = Int(tree[bar].value.prefix { $0.isNumber })
        pages = Self.pages(tree[bar]) ?? 1
    }

    /// How far the content of `frame` moved up between two trees of one screen: what most of their elements say, in
    /// points (down is negative); 0 when nothing moved. A lazy list only guesses where the parts off the screen are, so
    /// the ones in sight count more.
    func shift(from old: [PrototypeNode], to new: [PrototypeNode]) -> Int {
        let before = places(in: old), after = places(in: new)
        var votes: [Int: Int] = [:]
        for (key, top) in before {
            guard let now = after[key], now != top else { continue }
            let seen = [top, now].filter { $0 > Int(frame.minY) - 30 && $0 < Int(frame.maxY) }.count
            votes[top - now, default: 0] += [1, 10, 100][seen]
        }
        return votes.max { $0.value < $1.value }?.key ?? 0
    }

    // MARK: - Private

    /// The top of each element that is the only one of its kind, so two trees can be compared.
    private func places(in tree: [PrototypeNode]) -> [String: Int] {
        var tops: [String: Int] = [:], repeated: Set<String> = []
        for node in tree where !(node.identifier.isEmpty && node.label.isEmpty) && Self.pages(node) == nil
            && node.rect.minX >= frame.minX - 1 && node.rect.maxX <= frame.maxX + 1 && !node.rect.isEmpty {
            let key = "\(node.type)|\(node.identifier)|\(node.label)|\(node.frame[0])|\(node.frame[2])|\(node.frame[3])"
            if tops.updateValue(node.frame[1], forKey: key) != nil { repeated.insert(key) }
        }
        return tops.filter { !repeated.contains($0.key) }
    }

    /// The pages of a vertical scroll bar ("Barra de rolagem vertical, 2 páginas"); nil for anything else.
    private static func pages(_ node: PrototypeNode) -> Int? {
        guard node.is(.other), scrollBars.contains(where: node.label.hasPrefix) else { return nil }
        return Int(node.label.filter(\.isNumber))
    }

    /// The day's and the week's page of the calendar hide their bar.
    private static func withoutBar(in tree: [PrototypeNode], screen: CGRect) -> CGRect? {
        let tabs = tree.first { $0.is(.tabBar) && $0.rect.minY > screen.midY }?.rect.minY ?? screen.maxY
        let view = tree.last { node in
            scrollViews.contains { node.is($0) } && abs(node.rect.minX - screen.minX) < 1
                && node.rect.width > screen.width * 0.9 && node.rect.height > shortest && node.rect.minY < screen.midY
        }
        return view.map { CGRect(x: $0.rect.minX, y: $0.rect.minY, width: $0.rect.width, height: tabs - $0.rect.minY) }
    }
}

private extension PrototypeNode {
    var rect: CGRect {
        CGRect(x: frame[0], y: frame[1], width: frame[2], height: frame[3])
    }

    func `is`(_ kind: XCUIElement.ElementType) -> Bool {
        type == kind.rawValue
    }
}
