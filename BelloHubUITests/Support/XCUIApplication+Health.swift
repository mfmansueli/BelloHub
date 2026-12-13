//
//  XCUIApplication+Health.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// Launches on the Documents of the seeded client Ana Costa (`-uiSeed clientWithHealth`, `-uiRoute health`), where
    /// her papers live since the "Health and consents" folder went (D173). She has no paper yet.
    @MainActor
    static func launchedOnHealth(
        locale: String? = nil, largestText: Bool = false, extraArguments: [String] = []
    ) -> XCUIApplication {
        launchedForUITests(
            locale: locale, largestText: largestText,
            arguments: ["-uiSeed", "clientWithHealth", "-uiRoute", "health"] + extraArguments
        )
    }

    /// The words of each item of Documents' Add menu (F7, D272) in the localizations the audits walk
    /// (`AuditRun.standardLocales`: en, pt-BR, de, ar, hi), copied from Localizable.xcstrings: iOS does not pass a
    /// menu item's SwiftUI identifier on, so the item is found by its label. English only made HealthAudit stop at the
    /// first other language (W8: "Papel assinado" on screen, the walk looking for "Signed paper").
    static let documentAddLabels: [String: [String]] = [
        "clientRecord.documents.sendForm": [
            "Send form", "Enviar formulário", "Formular senden",
            "إرسال نموذج", "फ़ॉर्म भेजें"
        ],
        "clientRecord.documents.askSignature": [
            "Ask for a signature", "Pedir assinatura", "Unterschrift anfragen",
            "طلب توقيع", "हस्ताक्षर माँगें"
        ],
        "clientRecord.documents.fillForm": [
            "Fill in a form", "Preencher um formulário", "Formular ausfüllen",
            "تعبئة نموذج", "फ़ॉर्म भरवाएँ"
        ],
        "clientRecord.documents.signConsent": [
            "Sign a consent", "Assinar um consentimento", "Einwilligung unterschreiben",
            "توقيع موافقة", "सहमति पर हस्ताक्षर कराएँ"
        ],
        "clientRecord.documents.addConsent": [
            "Signed paper", "Papel assinado", "Unterschriebenes Papier",
            "ورقة موقّعة", "हस्ताक्षर किया हुआ काग़ज़"
        ],
        "clientRecord.documents.addFile": [
            "File", "Arquivo", "Datei",
            "ملف", "फ़ाइल"
        ],
        "clientRecord.documents.recordPatchTest": [
            "Patch test", "Teste de alergia", "Allergietest",
            "اختبار الحساسية", "एलर्जी टेस्ट"
        ]
    ]

    /// One item of Documents' Add menu, by its identifier or its words in any of the audited localizations.
    @MainActor
    func documentAddItem(_ choice: String) -> XCUIElement {
        menuItem(choice, labels: Self.documentAddLabels[choice] ?? [choice])
    }

    /// Taps Add on Documents and then one of its menu's items (`clientRecord.documents.addConsent`,
    /// `.recordPatchTest`, `.sendForm`). Add is beside the empty state while nothing is kept, then in a part's title.
    @MainActor
    func addDocument(_ choice: String, file: StaticString = #filePath, line: UInt = #line) {
        let add = buttons["clientRecord.documents.add"].firstMatch
        let found = add.waitToExist(timeout: 15) || scrollUntilExists(add)
        XCTAssertTrue(found, "no Add on Documents", file: file, line: line)
        // Add exists a moment before it can be tapped while a sheet slides away or the keyboard still covers it
        // (ConsentByLinkUITests failed on this tap once): wait for it, and scroll it into view only if it stays
        // covered.
        if !add.waitToBeHittable(timeout: 5) {
            scrollUntilHittable(add)
        }
        XCTAssertTrue(add.waitToBeHittable(timeout: 5), "Add on Documents cannot be tapped", file: file, line: line)
        add.tap()
        let item = documentAddItem(choice)
        // The last items of a long menu sit below its fold (AX5). A swipe on a menu that has nothing to scroll ends
        // on one of its items and chooses it, which closes the menu: stop once the menu is gone.
        for _ in 0 ..< 2 where !item.waitToBeHittable(timeout: 3) && collectionViews.firstMatch.exists {
            collectionViews.firstMatch.swipeUp()
        }
        XCTAssertTrue(item.waitToBeHittable(timeout: 5), "no \(choice) in Add", file: file, line: line)
        item.tap()
    }

    /// In the paper sheet of an existing record: opens "More" (D130, F4), where Delete sits, and brings Delete into
    /// view. True when Delete is there.
    @MainActor
    func openConsentMore(timeout: TimeInterval = 15) -> Bool {
        let delete = buttons["consent.deleteButton"]
        let more = element("consent.more")
        guard more.waitToExist(timeout: timeout) else { return false }
        if !delete.exists {
            scrollAboveBottomBar(more)
            more.tap()
        }
        return delete.waitToExist(timeout: 5) || scrollUntilExists(delete)
    }

    /// Closes the consent sheet after the walk went down it. At AX sizes the sheet's header scrolls away with its
    /// content (D195), so Close sits above the screen until the sheet is back at its top. The drags start low: near
    /// the top the tall header covers the upper half, and a drag on it does not move the content.
    @MainActor
    func closeConsentFromBelow() {
        let close = buttons["consent.closeButton"]
        let start = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        let end = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8))
        for _ in 0..<30 where !(close.exists && close.isHittable) { start.press(forDuration: 0.05, thenDragTo: end) }
        tapButton("consent.closeButton")
    }

    /// Launches on the form settings (6.14) of the seeded professional.
    @MainActor
    static func launchedOnFormTemplates(locale: String? = nil, largestText: Bool = false) -> XCUIApplication {
        launchedForUITests(
            locale: locale, largestText: largestText,
            arguments: ["-uiSeed", "onboarded", "-uiRoute", "formTemplates"]
        )
    }

    /// A button whose identifier starts with `prefix` (rows with an id in their identifier).
    @MainActor
    func button(withPrefix prefix: String) -> XCUIElement {
        buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix)).firstMatch
    }

    /// Any element whose identifier starts with `prefix`.
    @MainActor
    func element(withPrefix prefix: String) -> XCUIElement {
        descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix)).firstMatch
    }

    /// Taps a chip until it is selected. XCUITest scrolls a chip into view before it taps it, and a tap that lands
    /// while the scroll is still decelerating only stops the scroll, so the first tap can be lost.
    @MainActor
    func selectChip(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let chip = buttons[identifier].firstMatch
        XCTAssertTrue(chip.waitToExist(timeout: 15), "no chip \(identifier)", file: file, line: line)
        // The keyboard of the field typed just before covers the chips below it.
        dismissKeyboard()
        scrollAboveBottomBar(chip)
        for _ in 0..<3 {
            chip.tap()
            if chip.isSelected { return }
        }
        let copies = buttons.matching(identifier: identifier).count
        XCTFail(
            "the chip \(identifier) did not get selected: frame \(chip.frame), hittable \(chip.isHittable), "
                + "copies \(copies), value \(String(describing: chip.value)), \(saveScreenshot(named: "chip"))",
            file: file, line: line
        )
    }

    /// Picks a consent kind in the record sheet's kind row (a native inline menu since D108, no longer chips), by its
    /// English title: the tests that use it run in English.
    @MainActor
    func chooseConsentKind(_ englishTitle: String, file: StaticString = #filePath, line: UInt = #line) {
        dismissKeyboard()
        let item = menuItem("consent.kind.\(englishTitle)", englishLabel: englishTitle)
        for _ in 0..<3 {
            if !item.exists { tapButton("consent.kindPicker", file: file, line: line) }
            guard item.waitToBeHittable(timeout: 5) else { continue }
            item.tap()
            if item.waitToVanish(timeout: 5) { return }
        }
        XCTFail("the kind \(englishTitle) could not be chosen", file: file, line: line)
    }

    /// Taps a row that opens a sheet and waits for `expected`, tapping again if the first tap was lost to a scroll.
    @MainActor
    func tapRow(
        _ identifier: String, expecting expected: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        let row = buttons[identifier].firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 15), "no row \(identifier)", file: file, line: line)
        for _ in 0..<3 {
            scrollAboveBottomBar(row)
            row.tap()
            if element(expected).waitToExist(timeout: 8) { return }
        }
        XCTFail("tapping \(identifier) did not show \(expected)", file: file, line: line)
    }

    /// Types into a text field, tapping it again if the first tap was lost to a scroll.
    @MainActor
    func typeIntoField(_ text: String, identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let field = textFields[identifier].firstMatch
        XCTAssertTrue(field.waitToExist(timeout: 15), "no field \(identifier)", file: file, line: line)
        scrollAboveBottomBar(field)
        for _ in 0..<3 {
            field.tap()
            if field.value(forKey: "hasKeyboardFocus") as? Bool == true { break }
        }
        if field.value(forKey: "hasKeyboardFocus") as? Bool != true {
            let shot = saveScreenshot(named: "focus-lost")
            XCTFail("\(identifier) has no focus: \(shot) \(field.frame)", file: file, line: line)
            return
        }
        field.typeText(text)
    }

    /// Puts a switch in the wanted state. A switch outside a list only toggles on the switch itself, so after a
    /// plain tap the switch's edge is tapped: at the right in left-to-right languages, at the left in Arabic.
    @MainActor
    func setSwitch(_ identifier: String, on wanted: Bool, file: StaticString = #filePath, line: UInt = #line) {
        let toggle = switches[identifier]
        XCTAssertTrue(toggle.waitToExist(timeout: 15), "no switch \(identifier)", file: file, line: line)
        let target = wanted ? "1" : "0"
        // At the accessibility sizes `ToggleRow` stacks its words over the switch, which sits at the bottom leading
        // corner (TOGGLE-1): its centre is the row's inset plus half the switch from that corner. The row can then be
        // taller than the room above a sheet's Save bar, so only the switch is scrolled clear of it, and only the
        // switch is tapped: a tap elsewhere on the row could land on the bar and save the sheet.
        if launchArguments.contains(where: { $0.hasPrefix("UICTContentSizeCategoryAccessibility") }) {
            let isRightToLeft = launchArguments.contains("(ar)")
            let knob = { (row: CGRect) in
                CGRect(x: isRightToLeft ? row.maxX - 78 : row.minX + 16, y: row.maxY - 39, width: 62, height: 32)
            }
            scrollAboveBottomBar(toggle, clearing: knob)
            for _ in 0..<2 where (toggle.value as? String) != target {
                let corner = toggle.coordinate(withNormalizedOffset: CGVector(dx: isRightToLeft ? 1 : 0, dy: 1))
                corner.withOffset(CGVector(dx: isRightToLeft ? -47 : 47, dy: -23)).tap()
            }
        } else {
            scrollAboveBottomBar(toggle)
            for edge in [CGFloat?.none, nil, 0.92, 0.08] where (toggle.value as? String) != target {
                if let edge {
                    toggle.coordinate(withNormalizedOffset: CGVector(dx: edge, dy: 0.5)).tap()
                } else {
                    toggle.tap()
                }
            }
        }
        let shot = saveScreenshot(named: "switch")
        XCTAssertEqual(toggle.value as? String, target, "\(identifier) did not switch: \(shot)", file: file, line: line)
    }

    /// Closes the keyboard with its return key. A chip under the keyboard cannot be scrolled clear of it (the drag
    /// would land on the keys), and a tap there types instead of selecting.
    @MainActor
    func dismissKeyboard() {
        guard keyboards.firstMatch.exists else { return }
        let returnKey = keyboards.buttons.matching(NSPredicate(format: "label ==[c] 'return' OR label ==[c] 'done'"))
            .firstMatch
        // With a hardware keyboard attached the simulator keeps the software keyboard below the screen: its return
        // key exists but cannot be tapped, and there is nothing on screen to dismiss.
        guard returnKey.exists, returnKey.isHittable else { return }
        returnKey.tap()
        _ = keyboards.firstMatch.waitToVanish(timeout: 5)
    }

    /// Scrolls a sheet until `element` is clear of the Save bar that floats over its lower part. XCUITest believes
    /// anything inside the scroll view is visible, so a tap there would land on the bar. The drag ends with a hold,
    /// so the scroll does not coast and swallow the tap that follows. Does nothing when the element is already clear.
    @MainActor
    func scrollAboveBottomBar(_ element: XCUIElement, clearing part: (CGRect) -> CGRect = { $0 }) {
        let screen = windows.firstMatch.frame
        guard screen.height > 0 else { return }
        let bar = [
            "healthForm.saveButton", "patch.saveButton", "consent.saveButton", "formTemplates.saveButton",
            "visitForm.nextField", "treatmentFlow.form.saveButton",
            "recordHistory.correction.saveButton", "incident.saveButton", "exportRecord.exportButton",
            "photoPost.shareButton", "treatmentFlow.saved.doneButton", "visitDetail.continueButton",
            "formReview.finish", "formReview.next", "onboarding.profession.continueButton",
            "onboarding.services.continueButton"
        ].map { buttons[$0] }
            .first { $0.exists }
        // The floating tab bar covers the page too: a grid cell under it was a tap on Alerts (hi at AX5).
        let tab = buttons["main.tab.home"]
        let tabTop = tab.exists && tab.frame.minY > screen.height * 0.5 ? tab.frame.minY : screen.height
        let limit = min(bar?.frame.minY ?? screen.height, tabTop) - screen.height * 0.06
        // The drag starts above the bar (a drag that starts on it scrolls nothing), whatever the bar's height: at AX5
        // in German the incident's bar, with its hint, rises above the middle of the screen.
        var startY = max(0.25, min(0.55, limit / screen.height))
        var aim = screen.height * 0.35
        var last: CGRect?
        for _ in 0..<16 {
            let frame = part(element.frame)
            if frame.maxY <= limit && frame.minY >= screen.height * 0.1 { return }
            // A sheet's pinned header grows with the text: at AX5 in Portuguese and German the consent sheet's title
            // and subtitle reach below the middle of the screen, and a drag that starts on them scrolls nothing. When a
            // drag moved nothing, the next ones start just above the bar, in the strip of content left between the two,
            // and bring the element down to that strip too: higher up, the header would cover it and take the tap.
            if frame == last {
                startY = max(startY, limit / screen.height)
                aim = max(aim, limit - frame.height / 2 - screen.height * 0.02)
            }
            last = frame
            let move = max(-screen.height * 0.35, min(screen.height * 0.35, frame.midY - aim))
            let fraction = min(move / screen.height, startY - 0.1)
            // A drag that starts on a multi-line text field scrolls the field, not the sheet (the consent sheet at AX5
            // in German), so then it starts in the margin beside the fields.
            let centre = CGPoint(x: screen.midX, y: screen.height * startY)
            let fields = textFields.allElementsBoundByIndex + textViews.allElementsBoundByIndex
            let dx: CGFloat = fields.contains { $0.frame.contains(centre) } ? 0.03 : 0.5
            let start = coordinate(withNormalizedOffset: CGVector(dx: dx, dy: startY))
            let end = coordinate(withNormalizedOffset: CGVector(dx: dx, dy: startY - fraction))
            start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.4)
        }
    }

    /// Saves a screenshot to the test runner's temporary folder and returns where, for a failure message.
    @MainActor
    func saveScreenshot(named name: String) -> String {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(name).png")
        try? screenshot().pngRepresentation.write(to: url)
        return url.path
    }
}
