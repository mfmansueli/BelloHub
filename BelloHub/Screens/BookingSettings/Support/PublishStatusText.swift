//
//  PublishStatusText.swift
//  BelloHub
//

import Foundation

/// What the booking screens say about the state of her page, in one place so the More row, the link card and Share your
/// link never disagree (CLAUDE.md section 9, point 6). Pure: the Views only format the resources it returns.
enum PublishStatusText {
    /// The line under the More row: the page summary once the page is live, "Not online yet" before, "Offline" after
    /// she took it offline, and "Needs attention" when something only she can fix stops it (a failed first publish, a
    /// live page that takes no bookings, a refused change). A failure the app retries by itself keeps the summary: the
    /// page is still what it says. Nothing while the page is being read from the server at start (`confirming`, D204),
    /// so a page put online from her other iPhone never flashes "Not online yet".
    static func rowSubtitle(
        _ state: PublishState, confirming: Bool, pageSummary: LocalizedStringResource
    ) -> LocalizedStringResource? {
        if confirming && !state.isLive { return nil }
        return switch state {
        case .notOnline, .publishing(wasOnline: false):
            LocalizedStringResource("publish.row.notOnline", defaultValue: "Not online yet")
        case .stopped:
            stoppedTitle
        case .error(_, wasOnline: false), .blocked:
            attention
        case .error(let failure, wasOnline: true):
            failure.isRetryable ? pageSummary : attention
        case .online, .paused, .publishing(wasOnline: true):
            pageSummary
        }
    }

    /// "Offline": the page she took offline.
    static var stoppedTitle: LocalizedStringResource {
        LocalizedStringResource("publish.row.stopped", defaultValue: "Offline")
    }

    private static var attention: LocalizedStringResource {
        LocalizedStringResource("publish.row.attention", defaultValue: "Needs attention")
    }

    /// The notice on a live page that takes no bookings: why, and what opens bookings again.
    static func blocked(_ reason: PublishFailure) -> LocalizedStringResource {
        switch reason {
        case .needsService:
            // Switched off or waiting for a value (D256): either way no service can be booked.
            LocalizedStringResource(
                "publish.blocked.noBookable",
                defaultValue: "Online, but clients can't book until a service is switched on and has a price."
            )
        default:
            failure(reason, wasOnline: true)
        }
    }

    /// The status line on the link card and under the QR code: what clients will find at the link. Before her page is
    /// online, with `missing` required items, it counts them ("Not online yet · 1 item missing", D261). A pause says
    /// clients can still write, and names its return day ("Paused until Jan 5. …", MR-BB14) when `formatters`
    /// are given.
    static func linkStatus(_ state: PublishState, missing: Int = 0, formatters: Formatters? = nil)
        -> LocalizedStringResource {
        if !state.isLive, state != .stopped, missing > 0 {
            return LocalizedStringResource(
                "bookingSettings.link.notOnlineMissing", defaultValue: "Not online yet · \(missing) items missing"
            )
        }
        if case .paused(let until?) = state, let formatters {
            // The sentence's own period ends an abbreviated date ("5 de jan." in pt, "5 janv." in fr), never two.
            var day = formatters.dayMonth(until)
            if day.hasSuffix(".") { day.removeLast() }
            return LocalizedStringResource(
                "publish.status.pausedUntil",
                defaultValue: "Paused until \(day). Clients can still message you from this link."
            )
        }
        return switch state {
        case .online:
            LocalizedStringResource(
                "publish.status.online", defaultValue: "Online. Clients can book you with this link."
            )
        case .paused:
            LocalizedStringResource(
                "publish.status.paused", defaultValue: "Paused. Clients can still message you from this link."
            )
        case .publishing:
            LocalizedStringResource("publish.status.publishing", defaultValue: "Updating your page…")
        case .stopped:
            LocalizedStringResource(
                "publish.status.stopped",
                defaultValue: "Offline. Your link says you're not taking bookings."
            )
        case .blocked:
            LocalizedStringResource(
                "publish.status.cantBook",
                defaultValue: "Online, but clients can't book yet: no service is switched on with a price."
            )
        case .notOnline, .error(_, wasOnline: false):
            LocalizedStringResource(
                "bookingSettings.link.notOnline", defaultValue: "Preview only. The link works once you go online."
            )
        case .error(_, wasOnline: true):
            LocalizedStringResource(
                "publish.status.stale", defaultValue: "Online, but your latest changes are not on the page yet."
            )
        }
    }

    /// The sentence for a failure; it says whether the page that is already online keeps working.
    static func failure(_ failure: PublishFailure, wasOnline: Bool) -> LocalizedStringResource {
        switch failure {
        case .needsAddress:
            LocalizedStringResource("publish.error.needsAddress", defaultValue: "Choose your link first.")
        case .needsService:
            LocalizedStringResource(
                "publish.error.needsService", defaultValue: "Add at least one active service to put your page online."
            )
        case .incomplete:
            LocalizedStringResource(
                "publish.error.incomplete", defaultValue: "Finish what's marked Required to put your page online."
            )
        case .addressTaken:
            LocalizedStringResource(
                "publish.error.addressTaken", defaultValue: "That link is taken. Choose another one."
            )
        case .signedOut:
            LocalizedStringResource("publish.error.signedOut", defaultValue: "Sign in again to publish your page.")
        case .locked:
            LocalizedStringResource("publish.error.locked", defaultValue: "Unlock Bello Hub to publish your page.")
        case .busy:
            LocalizedStringResource(
                "publish.error.busy", defaultValue: "The server is busy. We will try again in a moment."
            )
        case .offline:
            offline(wasOnline: wasOnline)
        case .keyMismatch:
            LocalizedStringResource(
                "publish.error.keyMismatch",
                defaultValue: """
                Your page's form key doesn't match this iPhone, so publishing stopped. Try again; if it comes back, \
                contact support.
                """
            )
        case .rejected:
            LocalizedStringResource(
                "publish.error.rejected",
                defaultValue: "Your page could not be published. Check your details and try again."
            )
        }
    }

    private static func offline(wasOnline: Bool) -> LocalizedStringResource {
        if wasOnline {
            return LocalizedStringResource(
                "publish.error.offlineLive",
                defaultValue: """
                No connection. Your latest changes go to your page once you're connected.
                """
            )
        }
        return LocalizedStringResource(
            "publish.error.offline",
            defaultValue: "No connection. Try again once you're connected."
        )
    }

    /// Whether the failure line offers "Try again": it does unless she has to change something first (an address, a
    /// service) or sign in again.
    static func offersRetry(_ failure: PublishFailure) -> Bool {
        switch failure {
        case .needsAddress, .needsService, .incomplete, .addressTaken, .signedOut: false
        case .offline, .busy, .locked, .rejected, .keyMismatch: true
        }
    }
}
