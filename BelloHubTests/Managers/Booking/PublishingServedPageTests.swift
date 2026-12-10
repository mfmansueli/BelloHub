//
//  PublishingServedPageTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D204/D205 (the owner's two iPhones, 2026-12-07): her page is one per account. The 15 Pro said "not online yet"
/// while the 18 Pro Max kept the page online, then claimed an old address of hers ("teste") over the live one.
@Suite("PublishingService: her page as the server serves it")
@MainActor
struct PublishingServedPageTests {
    private let userID = PublishingRig.userID

    private func page(
        _ slug: String = "maria", accepting: Bool = true, until: Date? = nil, at: Date = TestClock.now
    ) -> ServedPage {
        ServedPage(slug: slug, inboxKey: nil, acceptingBookings: accepting, pausedUntil: until, updatedAt: at)
    }

    @Test("Online from her other iPhone: this one says online and publishes nothing by itself")
    func followsAnOnlinePage() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        await rig.repository.setAccountSlug("maria")
        await rig.repository.setServedPage(page())

        rig.service.start(userID: userID)
        rig.source.fireChange()

        #expect(await Wait.untilMain { rig.service.state == .online && !rig.service.isConfirmingPage })
        #expect(rig.defaults.string(forKey: DefaultsKey.publishingOnlineUserID) == userID, "it keeps it current too")
        await rig.service.syncNow()
        #expect(await rig.repository.profiles.isEmpty, "its own copy never goes over the newer page")
    }

    @Test("Paused with a return day: this one says paused until that day")
    func followsAPausedPage() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        let until = TestClock.now.addingTimeInterval(86_400)
        await rig.repository.setAccountSlug("maria")
        await rig.repository.setServedPage(page(accepting: false, until: until))

        rig.service.start(userID: userID)

        #expect(await Wait.untilMain { rig.service.state == .paused(until: until) })
    }

    @Test("Taken offline on her other iPhone: this one, online before, says offline and stops publishing")
    func followsAStoppedPage() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.defaults.set(userID, forKey: DefaultsKey.publishingOnlineUserID)
        await rig.repository.setAccountSlug("maria")
        await rig.repository.setServedPage(page(accepting: false))

        rig.service.start(userID: userID)
        rig.source.fireChange()

        #expect(await Wait.untilMain { rig.service.state == .stopped })
        await rig.service.syncNow()
        #expect(await rig.repository.profiles.isEmpty, "it never puts the page back online by itself")
    }

    @Test("This iPhone published last: it keeps the page current as before")
    func publishedHereLast() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.defaults.set(userID, forKey: DefaultsKey.publishingOnlineUserID)
        PublishedHere(defaults: rig.defaults).setDate(TestClock.now, userID: userID)
        await rig.repository.setAccountSlug("maria")
        await rig.repository.setServedPage(page(at: TestClock.now.addingTimeInterval(-60)))

        rig.service.start(userID: userID)
        await rig.service.syncNow()

        #expect(await rig.repository.profiles.count == 1)
        #expect(rig.service.state == .online)
    }

    @Test("The address the server holds replaces an old one on this iPhone, and is never claimed over")
    func adoptsTheServersAddress() async {
        let rig = PublishingRig(inputs: makePublishInputs(slug: "teste"))
        defer { rig.cleanUp() }
        var adopted: [String] = []
        rig.service.adoptAddress = { slug, _ in
            adopted.append(slug)
            rig.source.update { $0.setup.slug = slug }
        }
        await rig.repository.setAccountSlug("mariabonita")
        await rig.repository.setServedPage(page("mariabonita", accepting: false))

        rig.service.start(userID: userID)
        #expect(await Wait.untilMain { rig.service.state == .stopped })
        await rig.service.goOnlineAsync()

        #expect(adopted == ["mariabonita"])
        #expect(await rig.repository.claimedSlugs.isEmpty, "Go online changes nothing but the state")
        #expect(rig.service.state == .online)
    }

    @Test("An address she saved on this iPhone is hers: the next publish claims it")
    func claimsAnAddressChosenHere() async {
        let rig = PublishingRig(inputs: makePublishInputs(slug: "maria-new"))
        defer { rig.cleanUp() }
        rig.defaults.set(userID, forKey: DefaultsKey.publishingOnlineUserID)
        await rig.repository.setAccountSlug("maria")

        rig.service.start(userID: userID)
        rig.service.chooseAddress("maria-new")
        await rig.service.syncNow()

        #expect(await rig.repository.claimedSlugs == ["maria-new"])
        #expect(PublishedHere(defaults: rig.defaults).chosenAddress(userID: userID) == nil, "claimed: nothing pending")
    }

    @Test("A page at another address (an old one of hers that leads on) is not taken for hers")
    func ignoresARedirect() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        await rig.repository.setAccountSlug("maria")
        await rig.repository.setServedPage(page("maria-elsewhere"))

        rig.service.start(userID: userID)

        #expect(await Wait.untilMain { !rig.service.isConfirmingPage })
        #expect(rig.service.state == .notOnline)
    }

    @Test("No page on the server: still not online, and the row says nothing while it asks")
    func noPage() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }

        rig.service.start(userID: userID)
        #expect(rig.service.isConfirmingPage, "nothing about the page until the server answers")

        #expect(await Wait.untilMain { !rig.service.isConfirmingPage })
        #expect(rig.service.state == .notOnline)
    }

    @Test("With a key that opens none of her records the page is not followed (D201)")
    func notWithAKeyThatOpensNone() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        await rig.repository.setAccountSlug("maria")
        await rig.repository.setServedPage(page())
        rig.service.keyOpensNone = { true }

        rig.service.start(userID: userID)

        #expect(await Wait.untilMain { !rig.service.isConfirmingPage })
        #expect(rig.service.state == .notOnline)
        #expect(rig.defaults.string(forKey: DefaultsKey.publishingOnlineUserID) == nil)
    }
}
