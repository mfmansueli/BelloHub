//
//  PostLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("PostLayout")
struct PostLayoutTests {
    private static let everything = PostTemplate.allCases.flatMap { template in
        PostFormat.allCases.map { (template, $0) }
    }

    @Test("Every place is inside the picture, clear of the title and the footer, and no two photos touch",
          arguments: everything)
    func insideAndApart(template: PostTemplate, format: PostFormat) {
        for count in template.minimumPhotos...4 {
            for hasTitle in [true, false] {
                let layout = PostLayout.make(template, format: format, photoCount: count, hasTitle: hasTitle)
                let picture = CGRect(origin: .zero, size: format.size)
                #expect(!layout.slots.isEmpty)
                for slot in layout.slots {
                    #expect(picture.contains(slot.clip) && slot.frame.contains(slot.clip))
                    #expect(!slot.clip.intersects(layout.footer))
                    #expect(!hasTitle || !slot.clip.intersects(layout.title))
                    #expect(min(slot.clip.width, slot.clip.height) > 250, "a photo is never a sliver")
                }
                for (index, slot) in layout.slots.enumerated() {
                    for other in layout.slots.dropFirst(index + 1) {
                        let shared = slot.clip.intersection(other.clip)
                        #expect(shared.isNull || shared.width < 0.5 || shared.height < 0.5)
                    }
                }
            }
        }
    }

    @Test("Right to left mirrors the photos: before stays where reading starts", arguments: everything)
    func mirrored(template: PostTemplate, format: PostFormat) {
        let count = max(2, template.minimumPhotos)
        let plain = PostLayout.make(template, format: format, photoCount: count)
        let mirrored = PostLayout.make(template, format: format, photoCount: count, isRightToLeft: true)
        for (slot, other) in zip(plain.slots, mirrored.slots) {
            #expect(abs(slot.clip.minX - (PostFormat.width - other.clip.maxX)) < 0.01)
            #expect(slot.clip.minY == other.clip.minY && slot.photo == other.photo)
        }
        #expect(plain.title == mirrored.title && plain.footer == mirrored.footer)
    }

    @Test("Split draws both photos in one box and shows half of each, with the line between")
    func split() throws {
        let layout = PostLayout.make(.split, format: .feed, photoCount: 2)
        let mirrored = PostLayout.make(.split, format: .feed, photoCount: 2, isRightToLeft: true)
        #expect(layout.slots[0].frame == layout.slots[1].frame)
        #expect(layout.slots[0].clip.maxX == layout.slots[1].clip.minX)
        #expect(layout.dividerX == layout.slots[0].clip.maxX)
        #expect(layout.slots[0].rounds == .left && mirrored.slots[0].rounds == .right)
        #expect(mirrored.slots[0].clip.minX > mirrored.slots[1].clip.minX)
    }

    @Test("A carousel is two pictures with one photo each; without a name the photo takes its room")
    func carousel() {
        #expect(PostLayout.pageCount(.carousel) == 2 && PostLayout.pageCount(.story) == 1)
        let second = PostLayout.make(.carousel, format: .feed, photoCount: 2, page: 1)
        #expect(second.slots.map(\.photo) == [1])
        let bare = PostLayout.make(.carousel, format: .feed, photoCount: 2, page: 1, hasTitle: false)
        #expect(bare.title == .zero && bare.slots[0].clip.height > second.slots[0].clip.height)
    }

    @Test("The Story template stacks its photos only where the picture is tall, so none becomes a wide strip",
          arguments: PostFormat.allCases)
    func storyTemplate(format: PostFormat) {
        let slots = PostLayout.make(.story, format: format, photoCount: 2).slots
        #expect((slots[0].clip.minY < slots[1].clip.minY) == (format == .story))
        #expect((slots[0].clip.minX < slots[1].clip.minX) == (format != .story))
        for slot in slots { #expect(slot.clip.width < slot.clip.height * 1.6) }
    }

    @Test("A story keeps its first 250 px free, with a name and without one", arguments: PostTemplate.allCases)
    func storyTop(template: PostTemplate) {
        for hasTitle in [true, false] {
            let layout = PostLayout.make(
                template, format: .story, photoCount: max(2, template.minimumPhotos), hasTitle: hasTitle
            )
            #expect(layout.slots.allSatisfy { $0.clip.minY >= 250 })
            #expect(!hasTitle || layout.title.minY >= 250)
        }
    }

    @Test("Three sessions in a square stand side by side, the same size and taller than wide")
    func progressSquare() {
        let layout = PostLayout.make(.progress, format: .square, photoCount: 3)
        #expect(Set(layout.slots.map(\.clip.size.width)).count == 1 && Set(layout.slots.map(\.clip.minY)).count == 1)
        #expect(layout.slots.allSatisfy { $0.clip.height > $0.clip.width })
    }

    @Test("Three sessions: two and a wide one, stacked in a story; four: two by two")
    func progress() {
        let three = PostLayout.make(.progress, format: .feed, photoCount: 3)
        #expect(three.slots[2].clip.width > three.slots[0].clip.width * 2)
        let story = PostLayout.make(.progress, format: .story, photoCount: 3)
        #expect(Set(story.slots.map(\.clip.minX)).count == 1)
        let four = PostLayout.make(.progress, format: .feed, photoCount: 4)
        #expect(Set(four.slots.map(\.clip.width)).count == 1 && four.slots.count == 4)
    }
}
