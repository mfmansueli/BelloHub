//
//  MainNavigation.swift
//  BelloHub
//

import Observation
import SwiftUI

/// Where she is in the app: the selected tab and each tab's stack. `RootView` keeps it above `MainView`, so the place
/// survives `MainView` being built again: after a lock and unlock, and when she changes the interface language (the
/// whole tab view is rebuilt then, so navigation titles, tab names and every open screen are in the new language at
/// once; routine-a item 1). Cleared at sign-out.
///
/// It is also the one router (T1): `open(_:)` selects a tab and puts one screen on its stack, which is how a tapped
/// notification opens its item. To add a destination, add a case to `NotificationRoute` (the payload) and to
/// `NotificationDestination` (tab and screen); a screen that a tab can already push needs nothing here.
/// `openCalendar(on:)` is the one way another tab shows a day in Calendar.
@MainActor
@Observable
final class MainNavigation {
    var selection: MainTab
    var homePath = NavigationPath()
    var clientsPath = NavigationPath()
    var calendarPath = NavigationPath()
    var alertsPath = NavigationPath()
    var morePath: [MoreRoute] = []
    /// A place on the Alerts list to scroll to, set by a tapped notification; Alerts clears it once it is shown.
    var alertsFocus: AlertsFocus?
    /// Language and region should scroll to its time zone row (the time-zone notice, D215); the screen clears it once
    /// it has.
    var languageRegionShowsTimeZone = false
    /// Booking page should open on "Before going online" with the missing rows lit (Home's "See what's missing", Quick
    /// access's Go online and "See what's missing", D261); the screen clears it once it has shown it.
    var bookingPageReveal: MissingReveal?
    /// A day for Calendar to show, set by a screen of another tab (This week's day rows, WORK-21); Calendar clears it
    /// once it is shown.
    var calendarDay: Date?
    /// A record sheet for the Clients tab to present over the client it pushed (a reaction note, JOURNEY-14); the tab
    /// clears it once it is shown.
    var clientsRecordSheet: RecordSheet?
    /// The Clients list should show who has something new (Home's answers to see); the list clears it once it does.
    var showsClientsToReview = false
    /// The part of a client's record to show first (`openClientAbout`); the record takes it.
    private var clientsSection: ClientRecordSection?
    /// The field of About to mark there; taken with the section.
    private var clientsFieldKey: String?

    init(selection: MainTab = .home) {
        self.selection = selection
    }

    /// Selects the destination's tab and shows its screen on top of that tab's root.
    func open(_ destination: NotificationDestination, now: Date = Date()) {
        let path = path(for: destination.screen, now: now)
        switch destination.tab {
        case .home: homePath = path
        case .clients: clientsPath = path
        case .calendar: calendarPath = path
        case .alerts: alertsPath = path
        case .more: morePath = []
        }
        selection = destination.tab
    }

    /// The screens pushed for a destination; a focus, a day or a sheet over the profile is set on the way.
    private func path(for screen: NotificationDestination.Screen?, now: Date) -> NavigationPath {
        var path = NavigationPath()
        switch screen {
        case .agenda(let route): path.append(route)
        case .client(let clientID): path.append(ClientsRoute.profile(clientID: clientID))
        case .incident(let clientID, let incidentID):
            path.append(ClientsRoute.profile(clientID: clientID))
            clientsRecordSheet = .incidentDetail(clientID: clientID, incidentID: incidentID)
        case .formResponse(let clientID, let responseID):
            path.append(ClientsRoute.profile(clientID: clientID))
            path.append(RecordRoute.formResponse(clientID: clientID, responseID: responseID))
        case .healthAnswer(let clientID, let formID):
            path.append(ClientsRoute.profile(clientID: clientID))
            path.append(AgendaRoute.healthAnswer(clientID: clientID, formID: formID))
        case .alertsFocus(let focus): alertsFocus = focus
        case .calendarToday: calendarDay = now
        case nil: break
        }
        return path
    }

    /// Opens a setting on the More tab (`path`, as `QuickAccessItem.path` gives it): the one screen of that setting.
    func openMore(_ path: [MoreRoute]) {
        morePath = path
        selection = .more
    }

    /// Shows `day` in the Calendar tab, on its day view, with nothing pushed above it.
    func openCalendar(on day: Date) {
        calendarDay = day
        calendarPath = NavigationPath()
        selection = .calendar
    }

    /// The client's Edit screen on the Clients tab, over her profile so Back lands there (PRIV-03: Export data and
    /// Delete data live on Edit).
    func openClientEdit(_ clientID: UUID) {
        var path = NavigationPath()
        path.append(ClientsRoute.profile(clientID: clientID))
        path.append(ClientsRoute.edit(clientID: clientID))
        clientsPath = path
        selection = .clients
    }

    /// The client's record on the Clients tab, on About ("See in About", from an answer). The record takes it when it
    /// shows.
    func openClientAbout(_ clientID: UUID, fieldKey: String? = nil) {
        clientsSection = .info
        clientsFieldKey = fieldKey
        var path = NavigationPath()
        path.append(ClientsRoute.profile(clientID: clientID))
        clientsPath = path
        selection = .clients
    }

    /// The Clients list on "To review", with nothing pushed above it.
    func openClientsToReview() {
        clientsPath = NavigationPath()
        showsClientsToReview = true
        selection = .clients
    }

    /// The part of the record asked for, once.
    func takeClientsSection() -> (section: ClientRecordSection, fieldKey: String?)? {
        defer {
            clientsSection = nil
            clientsFieldKey = nil
        }
        return clientsSection.map { ($0, clientsFieldKey) }
    }

    func reset() {
        selection = .home
        homePath = NavigationPath()
        clientsPath = NavigationPath()
        calendarPath = NavigationPath()
        alertsPath = NavigationPath()
        morePath = []
        alertsFocus = nil
        calendarDay = nil
        clientsRecordSheet = nil
        showsClientsToReview = false
        clientsSection = nil
        clientsFieldKey = nil
    }
}
