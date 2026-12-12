//
//  PublishStatusTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PublishStatusText")
struct PublishStatusTextTests {
    private let summary = LocalizedStringResource("more.row.bookingPage.taking", defaultValue: "Taking bookings")
    private let english = Locale(identifier: "en")

    private func row(_ state: PublishState) -> String {
        PublishStatusText.rowSubtitle(state, confirming: false, pageSummary: summary)?.resolved(in: english) ?? ""
    }

    private func link(_ state: PublishState) -> String {
        PublishStatusText.linkStatus(state).resolved(in: english)
    }

    @Test("The More row says 'Not online yet' until the page exists, then the page summary")
    func rowSubtitle() {
        #expect(row(.notOnline) == "Not online yet")
        #expect(row(.publishing(wasOnline: false)) == "Not online yet")
        #expect(row(.error(.offline, wasOnline: false)) == "Needs attention")
        #expect(row(.online) == "Taking bookings")
        #expect(row(.paused(until: nil)) == "Taking bookings")
        #expect(row(.publishing(wasOnline: true)) == "Taking bookings")
        #expect(row(.error(.offline, wasOnline: true)) == "Taking bookings")
    }

    @Test("While her page is read from the server at start the row says nothing, never 'Not online yet' (D204)")
    func rowWhileConfirming() {
        #expect(PublishStatusText.rowSubtitle(.notOnline, confirming: true, pageSummary: summary) == nil)
        let live = PublishStatusText.rowSubtitle(.online, confirming: true, pageSummary: summary)
        #expect(live?.resolved(in: english) == "Taking bookings")
    }

    @Test("The More row tells the truth after go-live: offline, blocked, or a refused change")
    func rowAfterGoLive() {
        #expect(row(.stopped) == "Offline")
        #expect(row(.blocked(.needsService)) == "Needs attention")
        #expect(row(.error(.rejected, wasOnline: true)) == "Needs attention")
        #expect(row(.error(.signedOut, wasOnline: true)) == "Needs attention")
        #expect(row(.error(.busy, wasOnline: true)) == "Taking bookings")
    }

    @Test("An offline or blocked page says so on the link card, never 'Preview only'")
    func linkAfterGoLive() {
        #expect(link(.stopped) == "Offline. Your link says you're not taking bookings.")
        // Switched off or waiting for a value (D256): the words never claim which, the page's line does.
        let cantBook = "Online, but clients can't book yet: no service is switched on with a price."
        #expect(link(.blocked(.needsService)) == cantBook)
        let blocked = PublishStatusText.blocked(.needsService).resolved(in: english)
        #expect(blocked.contains("switched on and has a price"))
    }

    @Test("The link card says preview until online, and never claims a working link it does not have")
    func linkStatus() {
        #expect(link(.notOnline) == "Preview only. The link works once you go online.")
        #expect(link(.error(.needsAddress, wasOnline: false)) == "Preview only. The link works once you go online.")
        #expect(link(.online) == "Online. Clients can book you with this link.")
        #expect(link(.paused(until: nil)) == "Paused. Clients can still message you from this link.")
        #expect(link(.publishing(wasOnline: true)) == "Updating your page…")
        #expect(link(.error(.offline, wasOnline: true)) == "Online, but your latest changes are not on the page yet.")
        #expect(!link(.notOnline).hasPrefix("Online"))
    }

    @Test("A pause with a return day names it on the link card (MR-BB14), in the business time zone")
    func linkStatusPausedUntil() throws {
        let zone = try #require(TimeZone(identifier: "America/Sao_Paulo"))
        let formatters = Formatters(locale: english, timeZone: zone, currencyCode: "BRL")
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let day = try #require(calendar.date(from: DateComponents(year: 2027, month: 1, day: 5)))
        let paused = PublishStatusText.linkStatus(.paused(until: day), formatters: formatters).resolved(in: english)
        #expect(paused == "Paused until Jan 5. Clients can still message you from this link.")
        #expect(link(.paused(until: day)) == "Paused. Clients can still message you from this link.")
    }

    @Test("A date that ends in an abbreviation's period does not get a second one (pt-BR \"5 de jan.\")")
    func linkStatusPausedUntilOnePeriod() throws {
        let brazil = Locale(identifier: "pt-BR")
        let zone = try #require(TimeZone(identifier: "America/Sao_Paulo"))
        let formatters = Formatters(locale: brazil, timeZone: zone, currencyCode: "BRL")
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let day = try #require(calendar.date(from: DateComponents(year: 2027, month: 1, day: 5)))
        let paused = PublishStatusText.linkStatus(.paused(until: day), formatters: formatters).resolved(in: brazil)
        #expect(paused.contains("5"))
        #expect(!paused.contains(".."))
    }

    @Test("Before going online the link card counts what is missing; once online it never does (D261)")
    func linkCountsMissing() {
        let one = PublishStatusText.linkStatus(.notOnline, missing: 1).resolved(in: english)
        let two = PublishStatusText.linkStatus(.notOnline, missing: 2).resolved(in: english)
        #expect(one == "Not online yet · 1 item missing")
        #expect(two == "Not online yet · 2 items missing")
        #expect(PublishStatusText.linkStatus(.online, missing: 2).resolved(in: english) == link(.online))
        #expect(PublishStatusText.linkStatus(.stopped, missing: 2).resolved(in: english) == link(.stopped))
    }

    @Test("Every failure has its own sentence in every language, with no placeholder left")
    func failures() {
        for failure in PublishFailure.allCasesForTests {
            for wasOnline in [false, true] {
                let english = PublishStatusText.failure(failure, wasOnline: wasOnline).resolved(in: self.english)
                #expect(!english.isEmpty && !english.contains("publish.") && !english.contains("%"))
                for localization in AppLocalization.allCases where localization != .en && localization != .enGB {
                    let resource = PublishStatusText.failure(failure, wasOnline: wasOnline)
                    let text = resource.resolved(in: localization.locale)
                    #expect(text != english, "\(failure) in \(localization.rawValue)")
                    #expect(!text.contains("publish."))
                }
            }
        }
    }

    @Test("Offline says differently whether the page is already online")
    func offlineTwoWays() {
        let live = PublishStatusText.failure(.offline, wasOnline: true).resolved(in: english)
        let notYet = PublishStatusText.failure(.offline, wasOnline: false).resolved(in: english)
        #expect(live != notYet)
        // COPY-1: the live page's line says the changes reach the page later; the other offers to try again.
        #expect(live.contains("go to your page") && notYet.contains("Try again"))
    }

    @Test("Try again is offered unless she has to change something first")
    func retryOffer() {
        let offered: Set<PublishFailure> = [.offline, .busy, .locked, .rejected, .keyMismatch]
        for failure in PublishFailure.allCasesForTests {
            #expect(PublishStatusText.offersRetry(failure) == offered.contains(failure))
        }
    }

    @Test("The state knows whether the link works for clients")
    func isLive() {
        #expect(!PublishState.notOnline.isLive && !PublishState.publishing(wasOnline: false).isLive)
        #expect(!PublishState.error(.offline, wasOnline: false).isLive)
        #expect(PublishState.online.isLive && PublishState.paused(until: nil).isLive)
        #expect(PublishState.publishing(wasOnline: true).isLive && PublishState.error(.busy, wasOnline: true).isLive)
        #expect(PublishState.blocked(.needsService).isLive && !PublishState.stopped.isLive)
    }
}
