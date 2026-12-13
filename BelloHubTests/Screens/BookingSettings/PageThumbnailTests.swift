//
//  PageThumbnailTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PageThumbnail")
struct PageThumbnailTests {
    private let formatters = Formatters(locale: Locale(identifier: "en_US"), timeZone: .gmt, currencyCode: "EUR")

    private func makeSource(
        services: [Service] = [], trainings: [Credential] = [], readiness: [BookingReadiness.Entry] = []
    ) -> PageThumbnail.Source {
        PageThumbnail.Source(
            link: "bellohub.app/maria", displayName: "Maria Silva", businessName: "Studio Bella",
            professionName: "Esthetician", place: "Rua Augusta 1200", trainings: trainings, services: services,
            readiness: BookingReadiness(entries: readiness)
        )
    }

    @Test("Her name, business and profession read like the page's header")
    func header() {
        let page = PageThumbnail.make(makeSource(), formatters: formatters)
        #expect(page.name == "Maria Silva")
        #expect(page.detail == "Studio Bella · Esthetician")
        #expect(page.firstName == "Maria")
        #expect(page.initials == "MS")
    }

    @Test("Without her own name the business leads and is not repeated")
    func businessOnly() {
        var source = makeSource()
        source.displayName = ""
        let page = PageThumbnail.make(source, formatters: formatters)
        #expect(page.name == "Studio Bella")
        #expect(page.detail == "Esthetician")
    }

    @Test("The first three active services in her order, a waiting one without a price")
    func services() {
        let services = [
            Service(name: "Brows", durationMinutes: 30, priceAmount: 40, position: 1),
            Service(name: "Facial", durationMinutes: 60, priceAmount: nil, position: 0),
            Service(name: "Off", durationMinutes: 30, priceAmount: 10, isActive: false, position: 2),
            Service(name: "Lashes", durationMinutes: 90, priceAmount: 80, position: 3),
            Service(name: "Peel", durationMinutes: 45, priceAmount: 70, position: 4)
        ]
        let lines = PageThumbnail.make(makeSource(services: services), formatters: formatters).services
        #expect(lines.map(\.name) == ["Facial", "Brows", "Lashes"])
        #expect(lines[0].price == nil, "waiting for a value: the chip, not a price")
        #expect(lines[1].price != nil)
    }

    @Test("The first training with its details and how many more; hidden when she hides them")
    func training() {
        let trainings = [
            Credential(title: "Brow design", institution: "Brow Academy", year: 2023, position: 0),
            Credential(title: "Lash lift", position: 1)
        ]
        #expect(PageThumbnail.trainingLine(trainings, locale: formatters.locale)
                == "Brow design, Brow Academy · 2023 · +1")
        #expect(PageThumbnail.trainingLine([trainings[1]], locale: formatters.locale) == "Lash lift")
        #expect(PageThumbnail.trainingLine([], locale: formatters.locale) == nil)
        var source = makeSource(trainings: trainings)
        source.showsTraining = false
        #expect(PageThumbnail.make(source, formatters: formatters).training == nil)
    }

    @Test("The outline sits on each part the readiness rule finds missing or waiting, and only there")
    func attention() {
        let page = PageThumbnail.make(makeSource(readiness: [
            .init(item: .name, state: .done), .init(item: .place, state: .missing),
            .init(item: .services, state: .attention), .init(item: .hours, state: .missing),
            .init(item: .whatsApp, state: .open), .init(item: .link, state: .done)
        ]), formatters: formatters)
        #expect(page.attention == [.place, .services, .book])
    }

    @Test("Paused: the notice replaces the booking button")
    func paused() {
        var source = makeSource()
        source.pausedLines = ["Maria is not accepting new bookings right now.", "Send a message."]
        #expect(PageThumbnail.make(source, formatters: formatters).pausedLines?.count == 2)
        #expect(PageThumbnail.make(makeSource(), formatters: formatters).pausedLines == nil)
    }
}
