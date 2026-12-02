//
//  PostTemplateTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PostTemplate")
struct PostTemplateTests {
    @Test("Progress is offered from three photos, Split and Carousel from two")
    func available() {
        #expect(PostTemplate.available(photoCount: 0).isEmpty)
        #expect(PostTemplate.available(photoCount: 1) == [.sideBySide, .dark, .story])
        #expect(PostTemplate.available(photoCount: 2) == [.sideBySide, .split, .carousel, .dark, .story])
        #expect(PostTemplate.available(photoCount: 3) == PostTemplate.allCases)
    }

    @Test("Every format is 1080 pixels wide, in its ratio")
    func formats() {
        for format in PostFormat.allCases { #expect(format.size.width == 1080) }
        #expect(PostFormat.feed.size.height * 4 == 1080 * 5)
        #expect(PostFormat.story.size.height * 9 == 1080 * 16)
        #expect(PostFormat.square.size.height == 1080)
    }
}
