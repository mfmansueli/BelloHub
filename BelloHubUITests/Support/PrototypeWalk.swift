//
//  PrototypeWalk.swift
//  BelloHubUITests
//

import XCTest

/// One launch of the app for `PrototypeShotsUITests`: it taps its way through screens and saves one picture per code
/// of `design/prototype/app/catalog.json`.
///
/// Every step is soft: what it cannot reach is written down in `missed` and the walk goes on. A picture is saved only
/// when the element that proves the screen is there, so a lost walk never files a wrong screen under a code.
@MainActor
final class PrototypeWalk {
    let app: XCUIApplication
    private let folder: URL
    private(set) var missed: [String] = []
    /// A step failed and no screen has been proved since: `scrolled` would picture whatever is in front.
    private var isLost = false
    /// The last picture, and what was touched since: one entry per step, nil for a step that opens nothing by itself.
    private var lastCode: String?
    private var steps: [Step?] = []
    private(set) var links: [PrototypeLink] = []

    init(app: XCUIApplication, folder: URL) {
        self.app = app
        self.folder = folder
    }

    // MARK: - Pictures

    /// Saves the screen as `<code>.png` once the element `ready` is there.
    @discardableResult
    func shot(_ code: String, _ ready: String, timeout: TimeInterval = 10) -> Bool {
        shot(code, app.element(ready), named: ready, timeout: timeout)
    }

    /// Saves the screen once an element whose identifier starts with `prefix` is there.
    @discardableResult
    func shot(_ code: String, prefix: String, timeout: TimeInterval = 10) -> Bool {
        shot(code, app.element(withPrefix: prefix), named: "\(prefix)*", timeout: timeout)
    }

    @discardableResult
    func shot(_ code: String, _ ready: XCUIElement, named name: String, timeout: TimeInterval = 10) -> Bool {
        guard ready.waitToExist(timeout: timeout) else {
            miss("\(code): no \(name)")
            return false
        }
        isLost = false
        save(code)
        return true
    }

    /// Brings `ready` into view (scrolling down to it) and saves the screen.
    @discardableResult
    func shot(_ code: String, bringing ready: String) -> Bool {
        let target = app.element(ready)
        let wasThere = target.waitToExist(timeout: 2)
        guard wasThere || app.scrollUntilExists(target, limit: 10) else {
            miss("\(code): no \(ready)")
            return false
        }
        isLost = false
        let before = target.frame
        if !target.isHittable { app.scrollAboveBottomBar(target) }
        if steps.isEmpty, target.frame != before || !wasThere { steps = [Self.scroll] }
        save(code)
        return true
    }

    /// Scrolls the screen in front down and saves it: the lower part of the screen saved just before.
    func scrolled(_ code: String, times: Int = 1) {
        guard !isLost else {
            miss("\(code): the screen above it was not reached")
            return
        }
        let before = app.screenshot().pngRepresentation
        for _ in 0..<times { dragUp() }
        guard app.screenshot().pngRepresentation != before else {
            miss("\(code): nothing more below")
            return
        }
        if steps.isEmpty { steps = [Self.scroll] }
        save(code)
    }

    /// The parts below the screen just saved, one code each, every one overlapping the one above it.
    func parts(_ codes: String...) {
        for code in codes { scrolled(code) }
    }

    /// Opens a menu or a small box over the screen, saves it and closes it again by tapping beside it.
    @discardableResult
    func peek(_ code: String, _ identifier: String) -> Bool {
        guard tap(identifier) else { return false }
        return peeked(code)
    }

    /// The menu the last tap opened.
    @discardableResult
    func peeked(_ code: String) -> Bool {
        let opened = XCUIElement.poll(timeout: 4) { isMenuOpen }
        if opened { save(code) } else { miss("\(code): no menu") }
        closeMenu()
        return opened
    }

    // MARK: - Steps

    /// Taps the element with this identifier, scrolling to it when it is not on the screen.
    @discardableResult
    func tap(_ identifier: String, timeout: TimeInterval = 6) -> Bool {
        let any = app.element(identifier)
        guard any.waitToExist(timeout: timeout) || app.scrollUntilExists(any, limit: 8) else {
            return lose("no \(identifier) to tap")
        }
        let button = app.buttons[identifier].firstMatch
        return tap(button.exists ? button : any, named: identifier)
    }

    /// Taps the first element whose identifier starts with `prefix`.
    @discardableResult
    func tap(prefix: String, timeout: TimeInterval = 8) -> Bool {
        let element = app.element(withPrefix: prefix)
        guard element.waitToExist(timeout: timeout) || app.scrollUntilExists(element, limit: 8) else {
            return lose("no \(prefix)* to tap")
        }
        return tap(element, named: "\(prefix)*")
    }

    /// Taps only what can be tapped: a tap on an element off the screen makes XCUITest scroll to it, and when that
    /// fails the whole test stops (the tour's first run).
    @discardableResult
    func tap(_ element: XCUIElement, named name: String) -> Bool {
        guard element.waitToExist(timeout: 2) else { return lose("no \(name) to tap") }
        app.dismissKeyboard()
        if !element.isHittable { app.scrollAboveBottomBar(element) }
        _ = element.waitToBeEnabled(timeout: 5)
        if element.isHittable {
            touched(element)
            element.tap()
            return true
        }
        let frame = element.frame
        guard !frame.isEmpty, app.windows.firstMatch.frame.contains(CGPoint(x: frame.midX, y: frame.midY)) else {
            return lose("\(name) is not on the screen")
        }
        touched(element)
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        return true
    }

    /// Types into a text field or text view.
    @discardableResult
    func type(_ text: String, _ identifier: String) -> Bool {
        let field = app.descendants(matching: .any).matching(NSPredicate(
            format: "identifier == %@ AND (elementType == %d OR elementType == %d)", identifier,
            XCUIElement.ElementType.textField.rawValue, XCUIElement.ElementType.textView.rawValue
        )).firstMatch
        guard field.waitToExist(timeout: 5) || app.scrollUntilExists(field, limit: 6) else {
            return lose("no field \(identifier)")
        }
        if !field.isHittable { app.scrollAboveBottomBar(field) }
        guard field.isHittable else { return lose("field \(identifier) is not on the screen") }
        strayed()
        field.tap()
        field.typeText(text)
        return true
    }

    /// Picks a segment of a segmented choice by its position.
    @discardableResult
    func segment(_ identifier: String, _ index: Int) -> Bool {
        guard app.segmentedChoiceForm(identifier) != nil else { return lose("no choice \(identifier)") }
        let control = app.segmentedControls[identifier]
        let segment = control.exists ? control.buttons.element(boundBy: index) : app.element(identifier)
        touched(segment, as: "\(identifier)#\(index)")
        app.chooseSegment(identifier, index: index)
        return true
    }

    /// Opens a menu and taps one of its items, by identifier or by its Portuguese label.
    @discardableResult
    func menu(_ identifier: String, _ label: String, from trigger: String) -> Bool {
        guard tap(trigger) else { return false }
        let item = app.menuItem(identifier, englishLabel: label)
        guard item.waitToBeHittable(timeout: 5) else { return lose("no menu item \(identifier)") }
        touched(item, as: identifier)
        item.tap()
        return true
    }

    /// Turns on a switch that opens something.
    @discardableResult
    func flip(_ identifier: String, opens target: XCUIElement) -> Bool {
        let toggle = app.switches[identifier].firstMatch
        guard app.scrollUntilExists(toggle, limit: 8) else { return lose("no switch \(identifier)") }
        touched(toggle)
        app.flipSwitch(identifier, opens: target)
        return true
    }

    /// Holds an element until its menu opens.
    @discardableResult
    func hold(_ element: XCUIElement, named name: String) -> Bool {
        guard element.waitToBeHittable(timeout: 5) else { return lose("\(name) is not on the screen") }
        touched(element)
        element.press(forDuration: 1.2)
        return true
    }

    /// The walk did something of its own with the app: what comes next was not opened by the last tap.
    func strayed() {
        steps.append(nil)
    }

    /// Opens one of the tabs: Início, Clientes, Agenda, Alertas, Mais.
    @discardableResult
    func tab(_ position: Int) -> Bool {
        let tab = app.tab(position)
        guard tab.waitToExist(timeout: 15) else { return lose("no tab \(position)") }
        touched(tab, as: "tab:\(position)")
        tab.tap()
        return true
    }

    /// Opens a row of the Mais tab.
    @discardableResult
    func settings(_ row: String) -> Bool {
        tab(4) && tap(row)
    }

    func back() {
        let back = app.navigationBars.buttons.element(boundBy: 0)
        guard back.waitToBeHittable(timeout: 5) else {
            miss("no back button")
            return
        }
        strayed()
        back.tap()
    }

    /// Closes a menu or a question by tapping beside it.
    func tapAway(dy: CGFloat = 0.06) {
        strayed()
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: dy)).tap()
    }

    func swipeDown(_ times: Int = 2) {
        strayed()
        for _ in 0..<times { app.swipeDown() }
    }

    @discardableResult
    func waits(_ identifier: String, timeout: TimeInterval = 10) -> Bool {
        app.element(identifier).waitToExist(timeout: timeout) || lose("no \(identifier)")
    }

    func miss(_ what: String) {
        missed.append(what)
    }

    // MARK: - Private

    private static let widestMenu: CGFloat = 320

    private var isMenuOpen: Bool {
        let menu = app.collectionViews.firstMatch
        return menu.exists && menu.frame.width <= Self.widestMenu && menu.frame.height > 0
    }

    /// Taps beside the menu until it is gone: a tap in the status bar never reaches the app, and a menu left open
    /// takes the next tap of the walk (its options were chosen by accident in the second run).
    private func closeMenu() {
        strayed()
        let screen = app.windows.firstMatch.frame
        for (dx, dy) in [(0.5, 0.1), (0.5, 0.96), (0.03, 0.5), (0.97, 0.5), (0.5, 0.3)] where isMenuOpen {
            let point = CGPoint(x: screen.width * dx, y: screen.height * dy)
            guard !app.collectionViews.firstMatch.frame.contains(point) else { continue }
            app.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: dy)).tap()
            _ = XCUIElement.poll(timeout: 2) { !isMenuOpen }
        }
        if isMenuOpen { miss("a menu stayed open") }
    }

    /// A slow drag in the margin, with a stop at the end: the screen moves a little more than half its height and
    /// nothing is skipped, as a swipe's run does.
    private func dragUp() {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.97, dy: 0.74))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.97, dy: 0.2))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .fast, thenHoldForDuration: 0.3)
    }

    /// Something the walk touched.
    private struct Step {
        let id: String
        let label: String
        let frame: [Int]
    }

    private static let scroll = Step(id: "scroll", label: "", frame: [0, 0, 0, 0])

    private func touched(_ element: XCUIElement, as id: String? = nil) {
        steps.append(Step(
            id: id ?? element.identifier, label: element.label, frame: PrototypeNode.points(element.frame)
        ))
    }

    /// What opened this picture, when the last step was a tap.
    private func learn(_ code: String) {
        defer {
            lastCode = code
            steps = []
        }
        guard let step = steps.last ?? nil else { return }
        links.append(PrototypeLink(
            from: steps.count == 1 ? lastCode : nil, id: step.id, label: step.label, frame: step.frame, to: code
        ))
    }

    private func lose(_ what: String) -> Bool {
        isLost = true
        miss(what)
        return false
    }

    /// The picture is taken once two in a row are the same, so a sheet still rising is never caught. A screen that
    /// always moves (listening) is taken after three seconds.
    private func save(_ code: String) {
        var last = app.screenshot().pngRepresentation
        _ = XCUIElement.poll(timeout: 3) {
            let now = app.screenshot().pngRepresentation
            defer { last = now }
            return now == last
        }
        do {
            try XCUIScreen.main.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(code).png"))
            let tree = PrototypeNode.all(in: try app.snapshot())
            try JSONEncoder().encode(tree).write(to: folder.appendingPathComponent("\(code).tree.json"))
            learn(code)
        } catch {
            miss("\(code): \(error.localizedDescription)")
        }
    }
}
