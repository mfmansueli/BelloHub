//
//  OptionCheckRowLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("OptionCheckRowLayout")
struct OptionCheckRowLayoutTests {
    @Test func theCheckStaysBesideWhileTheLongestWordFitsBetweenTheDotAndTheCheck() {
        // 16 dot + 12 + 120 word + 12 + 20 check = 180
        #expect(OptionCheckRowLayout.fitsBeside(
            dotWidth: 16, widestWord: 120, checkWidth: 20, spacing: 12, width: 180
        ))
        #expect(!OptionCheckRowLayout.fitsBeside(
            dotWidth: 16, widestWord: 120, checkWidth: 20, spacing: 12, width: 179
        ))
    }

    @Test func withNoDotTheWordHasTheDotsRoom() {
        #expect(OptionCheckRowLayout.fitsBeside(
            dotWidth: nil, widestWord: 148, checkWidth: 20, spacing: 12, width: 180
        ))
    }

    @Test func widthsRoundUpSoAWordIsNeverGivenLessThanItNeeds() {
        #expect(!OptionCheckRowLayout.fitsBeside(
            dotWidth: nil, widestWord: 148.2, checkWidth: 20, spacing: 12, width: 180
        ))
    }
}
