//
//  AccessibilityAuditRulesTests.swift
//  BelloHubUITests
//

import XCTest

/// The rules of the shared accessibility audit (`AuditIssueFilter`, `LabelSweep`, `TallScript`, `AuditScreen`,
/// `KnownFinding`), proved on plain values: no app is launched, so the whole class takes milliseconds. They live in
/// the UI-test target because the audit does.
final class AccessibilityAuditRulesTests: XCTestCase {
    // MARK: - Screen names

    func testATaggedScreenNameSplitsIntoLocaleSizeAndName() {
        let screen = AuditScreen("pt-BR AX5 home, lower half")
        XCTAssertEqual(screen, AuditScreen(locale: "pt-BR", largestText: true, name: "home, lower half"))
        XCTAssertEqual(AuditScreen("de queue").locale, "de")
        XCTAssertFalse(AuditScreen("de queue").largestText)
        XCTAssertEqual(AuditScreen("es-419 AX5 plan").locale, "es-419")
    }

    func testANameWithoutALocaleIsEnglish() {
        let screen = AuditScreen("catalog buttons")
        XCTAssertEqual(screen.locale, "en")
        XCTAssertEqual(screen.name, "catalog buttons")
    }

    // MARK: - Filter

    func testWhatIsNotFullyOnScreenIsLeftForTheNextSwipe() {
        let below = makeElement(frame: CGRect(x: 0, y: 760, width: 200, height: 60))
        XCTAssertNotNil(dismissal(.hitRegion, below))
        let inside = makeElement(frame: CGRect(x: 0, y: 300, width: 200, height: 60))
        XCTAssertNil(dismissal(.hitRegion, inside))
    }

    func testTextInTheNavigationBarIsTheSystemsButAButtonThereIsNot() {
        let title = makeElement(type: .staticText, frame: CGRect(x: 100, y: 70, width: 150, height: 30))
        XCTAssertNotNil(dismissal(.clipped, title))
        let button = makeElement(type: .button, frame: CGRect(x: 340, y: 64, width: 30, height: 30))
        XCTAssertNil(dismissal(.description, button))
    }

    func testTheSystemKeyboardIsNeverTheApps() {
        let cell = makeElement(frame: CGRect(x: 0, y: 300, width: 80, height: 40))
        XCTAssertNotNil(dismissal(.hitRegion, cell, detail: "TUIPredictionViewCell is too small"))
    }

    func testAnInsightFigureMayKeepItsSize() {
        let figure = makeElement(type: .staticText, label: "12", frame: CGRect(x: 10, y: 300, width: 40, height: 30))
        XCTAssertNotNil(dismissal(.dynamicType, figure))
        let words = makeElement(type: .staticText, label: "Visits", frame: CGRect(x: 10, y: 300, width: 40, height: 30))
        XCTAssertNil(dismissal(.dynamicType, words))
    }

    func testAListedDurationSpokenInFullMayMeasureLongerThanItsLine() {
        let next = makeElement(identifier: "home.next.client", label: "Next up, in 31 minutes")
        XCTAssertNotNil(dismissal(.clipped, next))
        XCTAssertNil(dismissal(.hitRegion, next))
        let other = makeElement(identifier: "home.visit.1", label: "Camila Rocha")
        XCTAssertNil(dismissal(.clipped, other))
    }

    func testArabicAndHindiAreAuditedExceptForTheLatinMetricsForecast() {
        let line = CGRect(x: 10, y: 300, width: 200, height: 30)
        let arabic = makeElement(type: .staticText, label: "مواعيد اليوم", frame: line)
        let forecast = "Text may be clipped at larger Dynamic Type sizes"
        XCTAssertNotNil(dismissal(.clipped, arabic, detail: forecast, locale: "ar"))
        XCTAssertNil(dismissal(.clipped, arabic, detail: "The text is clipped", locale: "ar"))
        let hindi = makeElement(type: .staticText, label: "आज की मुलाकातें", frame: line)
        XCTAssertNil(dismissal(.description, hindi, detail: forecast, locale: "hi"))
        let latin = makeElement(type: .staticText, label: "Visits today", frame: line)
        XCTAssertNil(dismissal(.clipped, latin, detail: forecast, locale: "ar"))
    }

    func testTallScriptFindsArabicAndDevanagariOnly() {
        XCTAssertTrue(TallScript.contains("Maria · ١٢ زيارة"))
        XCTAssertTrue(TallScript.contains("नमस्ते"))
        XCTAssertFalse(TallScript.contains("Größe 12 · Çağrı"))
    }

    // MARK: - Labels

    func testAKeyReadAloudIsFoundButAWebAddressIsNot() {
        XCTAssertEqual(LabelSweep.problems(of: makeElement(label: "home.greeting")), [.identifierLike])
        XCTAssertTrue(LabelSweep.problems(of: makeElement(label: "bellohub.app")).isEmpty)
        XCTAssertTrue(LabelSweep.problems(of: makeElement(label: "Ana Costa, 14:00")).isEmpty)
        let ownIdentifier = makeElement(identifier: "clients.row.3", label: "clients.row.3")
        XCTAssertEqual(LabelSweep.problems(of: ownIdentifier), [.identifierLike])
    }

    func testSeparatorsIsolatesDatesAndEmojiAreFound() {
        XCTAssertEqual(LabelSweep.problems(of: makeElement(label: "Facial · 60 min")), [.separator])
        XCTAssertEqual(LabelSweep.problems(of: makeElement(label: "\u{2068}Ana\u{2069} booked")), [.isolateMarks])
        XCTAssertEqual(LabelSweep.problems(of: makeElement(label: "Visit on 2026-11-26")), [.isoDate])
        XCTAssertEqual(LabelSweep.problems(of: makeElement(label: "Saved ✨")), [.emoji])
        XCTAssertTrue(LabelSweep.problems(of: makeElement(label: "Room 12, #3")).isEmpty, "digits are not emoji")
    }

    func testAnUnlabelledButtonIsFoundButAnUnlabelledTextIsNot() {
        XCTAssertEqual(LabelSweep.problems(of: makeElement(type: .button, label: "")), [.emptyLabel])
        XCTAssertTrue(LabelSweep.problems(of: makeElement(type: .staticText, label: "")).isEmpty)
        var disabled = makeElement(type: .button, label: "")
        disabled.isEnabled = false
        XCTAssertTrue(LabelSweep.problems(of: disabled).isEmpty)
    }

    func testAButtonLabelStartsWithItsVisibleText() {
        var button = makeElement(type: .button, label: "Save visit")
        button.childTexts = ["Save"]
        XCTAssertTrue(LabelSweep.problems(of: button).isEmpty)
        button.label = "Store the visit"
        XCTAssertEqual(LabelSweep.problems(of: button), [.labelInName])
        button.label = "Julia Mendes, Deep Cleansing, 10:30–11:45"
        button.childTexts = ["Deep Cleansing."]
        XCTAssertTrue(LabelSweep.problems(of: button).isEmpty, "contains is enough (WCAG 2.5.3)")
        var avatar = makeElement(type: .button, label: "Quick access")
        avatar.childTexts = ["MS"]
        XCTAssertTrue(LabelSweep.problems(of: avatar).isEmpty, "initials are not what she says")
        var next = makeElement(type: .button, label: "0 de 13 preenchidos, Próximo, Anamnese do dia")
        next.childTexts = ["0/13", "Próximo", "Anamnese do dia"]
        XCTAssertTrue(LabelSweep.problems(of: next).isEmpty, "a count drawn in digits is read in words")
    }

    func testThePartsOfANamedControlNeedNoNameOfTheirOwn() {
        var knob = makeElement(type: .switch, label: "")
        XCTAssertEqual(LabelSweep.problems(of: knob), [.emptyLabel])
        knob.isInsideNamedControl = true
        XCTAssertTrue(LabelSweep.problems(of: knob).isEmpty)
    }

    func testTheEmptyPredictionBarIsTheKeyboardsButAButtonAboveItIsNot() {
        var typing = geometry
        typing.keyboard = CGRect(x: 0, y: 540, width: 402, height: 334)
        let cell = AuditedElement(type: .button, frame: CGRect(x: 134, y: 496, width: 134, height: 44))
        XCTAssertTrue(typing.isPredictionBarCell(cell))
        XCTAssertFalse(geometry.isPredictionBarCell(cell), "no keyboard, no prediction bar")
        let hindi = AuditedElement(type: .button, frame: CGRect(x: 342, y: 496, width: 48, height: 44))
        XCTAssertTrue(typing.isPredictionBarCell(hindi), "the Hindi bar's narrow last cell")
        let save = AuditedElement(
            identifier: "tagEditor.saveButton", type: .button, frame: CGRect(x: 20, y: 470, width: 362, height: 56)
        )
        XCTAssertFalse(typing.isPredictionBarCell(save))
        let unnamed = AuditedElement(type: .button, frame: CGRect(x: 20, y: 300, width: 134, height: 44))
        XCTAssertFalse(typing.isPredictionBarCell(unnamed), "an unnamed button higher up is still the app's")
    }

    func testTheSheetGrabberAndTheReorderGripAreTheSystems() {
        let window = CGRect(x: 0, y: 0, width: 402, height: 874)
        let grabber = CGRect(x: 151, y: 58, width: 100, height: 24)
        XCTAssertTrue(LabelSweep.isSystemDrawnShape(grabber, type: .button, identifier: "", in: window))
        let narrow = CGRect(x: 0, y: 0, width: 390, height: 844)
        let smallGrabber = CGRect(x: 147.5, y: 389, width: 95, height: 23)
        XCTAssertTrue(LabelSweep.isSystemDrawnShape(smallGrabber, type: .button, identifier: "", in: narrow))
        let grip = CGRect(x: 344, y: 424, width: 27, height: 44)
        XCTAssertTrue(LabelSweep.isSystemDrawnShape(grip, type: .button, identifier: "", in: window))
        let edit = CGRect(x: 353, y: 524, width: 28, height: 44)
        XCTAssertFalse(LabelSweep.isSystemDrawnShape(edit, type: .button, identifier: "profile.edit", in: window))
        let middle = CGRect(x: 180, y: 424, width: 27, height: 44)
        XCTAssertFalse(LabelSweep.isSystemDrawnShape(middle, type: .button, identifier: "", in: window))
    }

    func testAnAddressInASentenceIsNeitherAnIdentifierNorOutOfReach() {
        let line = CGRect(x: 0, y: 0, width: 159, height: 22)
        let link = makeElement(type: .link, label: "https://bellohub.app", frame: line)
        XCTAssertTrue(LabelSweep.problems(of: link).isEmpty)
        XCTAssertFalse(LabelSweep.isOutOfReach(link, minimum: ReachSize.standard.rawValue))
        let mail = makeElement(type: .link, label: "help@bellohub.app", frame: line)
        XCTAssertFalse(LabelSweep.isOutOfReach(mail, minimum: ReachSize.standard.rawValue))
        let more = makeElement(type: .link, label: "Read more", frame: CGRect(x: 0, y: 0, width: 80, height: 22))
        XCTAssertTrue(LabelSweep.isOutOfReach(more, minimum: ReachSize.standard.rawValue))
    }

    func testAKnownFindingWithNoScreenMatchesEveryScreen() {
        let known = KnownFinding(id: "F2-15", screen: "", rule: "reach", element: "treatmentFlow.")
        let chip = makeElement(identifier: "treatmentFlow.form.field.a", type: .button)
        let finding = AuditFinding(screen: AuditScreen("hi review"), rule: .reach(.glove), element: chip, detail: "")
        XCTAssertTrue(known.matches(finding))
    }

    func testALineReadLongerThanItIsDrawnIsNotClippedButOtherTextIs() {
        let frame = CGRect(x: 100, y: 164, width: 185, height: 20)
        let service = makeElement(
            identifier: "appointment.service", label: "Brazilian Glow, 1 hour, 30 minutes", frame: frame
        )
        XCTAssertNotNil(dismissal(.clipped, service))
        XCTAssertNil(dismissal(.dynamicType, service), "only the clipped heuristic reads the spoken label")
        let other = makeElement(identifier: "appointment.when", label: "Today, 3:00 PM", frame: frame)
        XCTAssertNil(dismissal(.clipped, other))
    }

    func testAvatarInitialsMayKeepTheirSize() {
        let initials = makeElement(label: "MS", frame: CGRect(x: 338, y: 300, width: 44, height: 44))
        XCTAssertNotNil(dismissal(.dynamicType, initials))
        let word = makeElement(label: "Visits", frame: CGRect(x: 338, y: 300, width: 44, height: 44))
        XCTAssertNil(dismissal(.dynamicType, word))
    }

    func testAScreenWithoutTraitsCannotBeCheckedForAHeading() {
        XCTAssertNil(LabelSweep.hasHeader([makeElement(label: "Today")]))
        var heading = makeElement(label: "Today")
        heading.traits = AuditedElement.headerTrait
        var text = makeElement(label: "Ana")
        text.traits = 0
        XCTAssertEqual(LabelSweep.hasHeader([text]), false)
        XCTAssertEqual(LabelSweep.hasHeader([text, heading]), true)
    }

    func testReachMeasuresTheShorterSideOfAControl() {
        let small = makeElement(type: .button, label: "Edit", frame: CGRect(x: 0, y: 0, width: 80, height: 22))
        XCTAssertTrue(LabelSweep.isOutOfReach(small, minimum: ReachSize.standard.rawValue))
        XCTAssertFalse(LabelSweep.isOutOfReach(small, minimum: ReachSize.grid.rawValue - 2))
        let row = makeElement(type: .button, label: "Ana", frame: CGRect(x: 0, y: 0, width: 360, height: 44))
        XCTAssertFalse(LabelSweep.isOutOfReach(row, minimum: ReachSize.standard.rawValue))
        XCTAssertTrue(LabelSweep.isOutOfReach(row, minimum: ReachSize.glove.rawValue))
        let text = makeElement(type: .staticText, label: "Ana", frame: CGRect(x: 0, y: 0, width: 30, height: 20))
        XCTAssertFalse(LabelSweep.isOutOfReach(text, minimum: ReachSize.standard.rawValue))
        var segment = makeElement(type: .button, label: "Week", frame: CGRect(x: 0, y: 0, width: 181, height: 32))
        segment.isSystemSized = true
        XCTAssertFalse(LabelSweep.isOutOfReach(segment, minimum: ReachSize.standard.rawValue))
    }

    // MARK: - Known findings

    func testAKnownFindingMatchesItsScreenRuleAndElementOnly() {
        let known = KnownFinding(id: "F1-01", screen: "home", rule: "reach", element: "home.quick.")
        let element = makeElement(identifier: "home.quick.newAppointment", type: .button)
        let finding = AuditFinding(
            screen: AuditScreen("de AX5 home, lower half"), rule: .reach(.standard), element: element, detail: ""
        )
        XCTAssertTrue(known.matches(finding))
        let other = AuditFinding(
            screen: AuditScreen("de alerts"), rule: .reach(.standard), element: element, detail: ""
        )
        XCTAssertFalse(known.matches(other))
        let otherRule = AuditFinding(
            screen: AuditScreen("de home"), rule: .audit(.hitRegion), element: element, detail: ""
        )
        XCTAssertFalse(known.matches(otherRule))
    }

    func testAKnownFindingTakesAlternativesAndASize() {
        let known = KnownFinding(
            id: "F1-01", screen: "day|week", rule: "label.emptyLabel", sizes: [CGSize(width: 38, height: 36)]
        )
        let item = makeElement(type: .button, label: "", frame: CGRect(x: 290, y: 66, width: 38.4, height: 36))
        let onWeek = AuditFinding(screen: AuditScreen("ar week"), rule: .label(.emptyLabel), element: item, detail: "")
        XCTAssertTrue(known.matches(onWeek))
        let bigger = makeElement(type: .button, label: "", frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        let other = AuditFinding(screen: AuditScreen("day"), rule: .label(.emptyLabel), element: bigger, detail: "")
        XCTAssertFalse(known.matches(other), "another unnamed button on the same screen still fails")
    }

    // MARK: - Helpers

    private let geometry = AuditGeometry(
        window: CGRect(x: 0, y: 0, width: 402, height: 874), visibleBottom: 790,
        navigationBar: CGRect(x: 0, y: 54, width: 402, height: 54)
    )

    private func makeElement(
        identifier: String = "", type: XCUIElement.ElementType = .staticText, label: String = "Today",
        frame: CGRect = CGRect(x: 20, y: 300, width: 200, height: 44)
    ) -> AuditedElement {
        AuditedElement(identifier: identifier, label: label, type: type, frame: frame)
    }

    private func dismissal(
        _ kind: AuditIssueKind, _ element: AuditedElement, detail: String = "", locale: String = "en",
        geometry: AuditGeometry? = nil
    ) -> String? {
        AuditIssueFilter.dismissal(
            kind: kind, element: element, detail: detail,
            screen: AuditScreen(locale: locale, largestText: false, name: "home"), geometry: geometry ?? self.geometry
        )
    }
}

// MARK: - Text sizes held on purpose

extension AccessibilityAuditRulesTests {
    func testASegmentOfAOneRowChoiceMayHoldItsSize() {
        var withGrid = geometry
        withGrid.segmentGrids = [CGRect(x: 22, y: 440, width: 358, height: 64)]
        let segment = makeElement(label: "Histórico", frame: CGRect(x: 22, y: 451, width: 89, height: 44))
        let held = "Dynamic Type font sizes are partially unsupported: User will not be able to change the font size"
        let fixed = "Dynamic Type font sizes are unsupported: User will not be able to change the font size"
        XCTAssertNotNil(dismissal(.dynamicType, segment, detail: held, geometry: withGrid))
        XCTAssertNotNil(dismissal(.dynamicType, segment, detail: fixed, geometry: withGrid), "held at AX5 (D136)")
        XCTAssertNil(dismissal(.clipped, segment, geometry: withGrid), "a word cut in its segment still fails")
        let below = makeElement(label: "Glow Facial", frame: CGRect(x: 90, y: 560, width: 92, height: 22))
        XCTAssertNil(dismissal(.dynamicType, below, detail: held, geometry: withGrid))
    }

    func testARowTitleOfHerWordsMayHoldASmallerSizeButNotAFixedOne() {
        let title = makeElement(
            identifier: "wordFit.title", label: "Consentimento de tratamento",
            frame: CGRect(x: 92, y: 575, width: 250, height: 22)
        )
        let held = "Dynamic Type font sizes are partially unsupported: User will not be able to change the font size"
        let fixed = "Dynamic Type font sizes are unsupported: User will not be able to change the font size"
        XCTAssertNotNil(dismissal(.dynamicType, title, detail: held))
        XCTAssertNil(dismissal(.dynamicType, title, detail: fixed), "a fixed size still fails")
        XCTAssertNil(dismissal(.clipped, title, detail: held), "a cut title still fails")
    }

    func testWordsEndingWithTheAppsOwnEllipsisAreNotCut() {
        let preview = makeElement(
            label: "Oily, Dry, Combination…", frame: CGRect(x: 54, y: 518, width: 161, height: 20)
        )
        XCTAssertNotNil(dismissal(.clipped, preview))
        XCTAssertNil(dismissal(.clipped, makeElement(label: "Oily, Dry, Combination")), "a cut keeps its words")
    }

    func testARowOfANativeListPushedOffWhileTheTextGrowsIsTheAuditsButAFixedSizeIsNot() {
        var withList = geometry
        withList.lists = [CGRect(x: 0, y: 108, width: 402, height: 682)]
        let header = makeElement(label: "Options", frame: CGRect(x: 16, y: 663, width: 370, height: 28))
        let partly = "Dynamic Type font sizes are partially unsupported: User will not be able to change the font size"
        let fixed = "Dynamic Type font sizes are unsupported: User will not be able to change the font size"
        XCTAssertNotNil(dismissal(.dynamicType, header, detail: partly, geometry: withList))
        XCTAssertNil(dismissal(.dynamicType, header, detail: fixed, geometry: withList))
        XCTAssertNil(dismissal(.dynamicType, header, detail: partly), "outside a list it is the app's")
    }
}
