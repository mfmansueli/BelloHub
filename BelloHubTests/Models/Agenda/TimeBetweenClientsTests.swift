//
//  TimeBetweenClientsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// One owner of the suggested time between clients (w5-onb contract): home visits need the trip, otherwise the
/// profession's routine, otherwise the app's standard.
@Suite("TimeBetweenClients")
struct TimeBetweenClientsTests {
    @Test("Home visits (only or as well) suggest 30 minutes, whatever the profession",
          arguments: [WorkplaceMode.clientHomes, .both])
    func travel(mode: WorkplaceMode) {
        #expect(TimeBetweenClients.suggestedMinutes(profession: .barber, mode: mode) == 30)
        #expect(TimeBetweenClients.suggestedMinutes(profession: nil, mode: mode) == 30)
    }

    @Test("At her place, or never chosen: the profession's routine")
    func profession() {
        #expect(TimeBetweenClients.suggestedMinutes(profession: .barber, mode: .studio) == 5)
        #expect(TimeBetweenClients.suggestedMinutes(profession: .hair, mode: nil) == 10)
        #expect(TimeBetweenClients.suggestedMinutes(profession: .tattoo, mode: nil) == 30)
        #expect(TimeBetweenClients.suggestedMinutes(profession: nil, mode: nil)
            == AvailabilitySettings.defaultBufferMinutes)
    }

    @Test("The starter week takes the rule; the Booking page suggestion too")
    func users() {
        #expect(AvailabilitySettings.starter(timeZoneID: "Europe/Lisbon", mode: .clientHomes).bufferMinutes == 30)
        #expect(AvailabilitySettings.starter(timeZoneID: "Europe/Lisbon").bufferMinutes
            == AvailabilitySettings.defaultBufferMinutes)
        #expect(ProfessionAgendaDefaults.suggestion(for: [.barber], mode: .both)?.defaults.bufferMinutes == 30)
        #expect(ProfessionAgendaDefaults.suggestion(for: [.barber])?.defaults.bufferMinutes == 5)
    }
}
