//
//  EditAppointmentCatalogChangeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Edit and Delete on Edit appointment's pushed service and add-on lists (PICK-2): the lists are read again, and a
/// choice that is gone leaves the edit; deleting from her list never changes what the visit was booked with.
@Suite("EditAppointmentViewModel catalog changes")
@MainActor
struct EditAppointmentCatalogChangeTests {
    private func loaded(_ store: AppointmentTestStore, visitID: UUID) async -> EditAppointmentViewModel {
        let model = EditAppointmentViewModel(
            appointmentID: visitID, appointments: store.appointments, vault: store.vault,
            toasts: ToastProbe().service, now: { [now = store.now] in now }
        )
        await model.loadAsync()
        return model
    }

    @Test("A deleted service she had chosen goes back to the visit's own, and leaves the list")
    func deletedServiceIsDropped() async throws {
        let store = await AppointmentTestStore()
        let brows = Service(name: "Brow lamination", durationMinutes: 45)
        await store.repository.save(brows)
        let visit = await store.save(hoursFromNow: 24)
        let model = await loaded(store, visitID: visit.id)
        model.serviceID = brows.id

        await store.repository.deleteService(id: brows.id)
        await model.servicesDidChange()

        #expect(model.serviceID == nil, "nil keeps the visit's own service")
        #expect(model.services.isEmpty)
    }

    @Test("A service switched off in its editor leaves the list; the others stay")
    func switchedOffServiceLeaves() async throws {
        let store = await AppointmentTestStore()
        var brows = Service(name: "Brow lamination", durationMinutes: 45)
        let peel = Service(name: "Peel", durationMinutes: 30, position: 1)
        await store.repository.save(brows)
        await store.repository.save(peel)
        let visit = await store.save(hoursFromNow: 24)
        let model = await loaded(store, visitID: visit.id)
        model.serviceID = peel.id

        brows.isActive = false
        await store.repository.save(brows)
        await model.servicesDidChange()

        #expect(model.services.map(\.id) == [peel.id])
        #expect(model.serviceID == peel.id)
    }

    // MARK: - Add-ons

    @Test("A deleted add-on she had ticked leaves the list and the edit")
    func deletedAddOnIsDropped() async throws {
        let store = await AppointmentTestStore()
        let tint = AddOn(id: UUID(), name: "Tint", minutes: 10, priceAmount: nil, isOffered: true, position: 0)
        await store.repository.save(tint)
        let visit = await store.save(hoursFromNow: 24)
        let model = await loaded(store, visitID: visit.id)
        model.setAddOns([tint.id])
        #expect(model.offeredAddOnIDs == [tint.id], "her own row: Edit and Delete")

        await store.repository.deleteAddOn(id: tint.id)
        await model.addOnsDidChange()

        #expect(model.addOnIDs.isEmpty && model.availableAddOns.isEmpty)
    }

    @Test("An add-on the visit was booked with stays as booked when she deletes it from her list")
    func bookedAddOnStays() async throws {
        let store = await AppointmentTestStore()
        let tint = AddOn(id: UUID(), name: "Tint", minutes: 10, priceAmount: nil, isOffered: true, position: 0)
        await store.repository.save(tint)
        var visit = await store.save(hoursFromNow: 24)
        visit.addOns = [AppointmentAddOn(addOnID: tint.id, name: "Tint", minutes: 10)]
        await store.repository.save(visit)
        let model = await loaded(store, visitID: visit.id)

        await store.repository.deleteAddOn(id: tint.id)
        await model.addOnsDidChange()

        #expect(model.addOnIDs == [tint.id])
        #expect(model.availableAddOns.map(\.addOnID) == [tint.id])
        #expect(model.offeredAddOnIDs.isEmpty, "no longer on her list: nothing to edit or delete")
    }

    // MARK: - Shows with (D190)

    @Test("Only the add-ons that show with the chosen service are offered, as in New appointment")
    func addOnsFollowTheChosenService() async throws {
        let store = await AppointmentTestStore()
        let brows = Service(name: "Brow lamination", category: "Brows", durationMinutes: 45)
        let peel = Service(name: "Peel", durationMinutes: 30, position: 1)
        await store.repository.save(brows)
        await store.repository.save(peel)
        let tint = AddOn(
            id: UUID(), name: "Tint", minutes: 10, priceAmount: nil, isOffered: true, position: 0,
            showsWithCategories: ["Brows"]
        )
        let mask = AddOn(id: UUID(), name: "Mask", minutes: 15, priceAmount: nil, isOffered: true, position: 1)
        await store.repository.save(tint)
        await store.repository.save(mask)
        let visit = await store.save(hoursFromNow: 24)
        let model = await loaded(store, visitID: visit.id)

        model.chooseService(peel.id, options: [])
        #expect(model.availableAddOns.map(\.addOnID) == [mask.id], "Tint shows with Brows only")

        model.chooseService(brows.id, options: [])
        #expect(model.availableAddOns.map(\.addOnID) == [tint.id, mask.id])
        #expect(model.offeredAddOnIDs == [tint.id, mask.id])
    }

    @Test("An add-on the visit was booked with stays, even when it does not show with the new service")
    func bookedAddOnStaysAfterServiceChange() async throws {
        let store = await AppointmentTestStore()
        let peel = Service(name: "Peel", durationMinutes: 30)
        await store.repository.save(peel)
        let tint = AddOn(
            id: UUID(), name: "Tint", minutes: 10, priceAmount: nil, isOffered: true, position: 0,
            showsWithCategories: ["Brows"]
        )
        await store.repository.save(tint)
        var visit = await store.save(hoursFromNow: 24)
        visit.addOns = [AppointmentAddOn(addOnID: tint.id, name: "Tint", minutes: 10)]
        await store.repository.save(visit)
        let model = await loaded(store, visitID: visit.id)

        model.chooseService(peel.id, options: [])

        #expect(model.availableAddOns.map(\.addOnID) == [tint.id])
        #expect(model.addOnIDs == [tint.id])
    }
}
