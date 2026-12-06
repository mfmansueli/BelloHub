//
//  FormTestStripContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// The words of the test's lilac strip (D188, E): ink on the clients' wash, measured with and without Increase
/// Contrast.
@MainActor
@Suite("FormTestStrip contrast")
struct FormTestStripContrastTests {
    @Test("The strip's words reach 4.5:1, 7:1 with Increase Contrast", arguments: Appearance.all)
    func wordsAreRead(appearance: Appearance) {
        let pair = ContrastPair(
            name: "ink on the clients wash", foreground: Palette.ink, background: IconTile.Area.clients.wash,
            minimum: 4.5
        )
        let ratio = pair.ratio(in: appearance)
        let minimum = appearance.isIncreasedContrast ? 7 : pair.minimum
        #expect(ratio >= minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
    }
}
