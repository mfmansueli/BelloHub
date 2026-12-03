//
//  PhoneLicenseTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("PhoneLicenseText")
struct PhoneLicenseTextTests {
    @Test("Lines of a paragraph are joined, and blank lines and rules end it")
    func paragraphs() {
        let text = "One\ntwo\n\nThree\n--------\nFour\n   \n"
        #expect(PhoneLicenseText.paragraphs(of: text) == ["One two", "Three", "Four"])
    }

    @Test("The app carries both licenses")
    func bundled() {
        let all = PhoneLicenses.paragraphs().joined(separator: "\n")
        #expect(all.contains("MIT License") && all.contains("Apache License"))
        #expect(all.contains("Copyright (c) 2016 @catamphetamine") && all.contains("Libphonenumber Authors"))
    }
}
