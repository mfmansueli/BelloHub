//
//  PublishPayloads+Limits.swift
//  BelloHub
//

extension PublishPayloads {
    /// The most services a page lists, equal to `services.max(60)` in firebase/functions/src/contracts/profile.ts:
    /// more would be refused with a generic error, so the page takes the first ones in her order and Booking page
    /// says so (SET-15).
    static let servicesLimit = 60

    /// The services a page lists: the first `servicesLimit`, in the order given.
    static func limited(_ services: [Service]) -> ArraySlice<Service> {
        services.prefix(servicesLimit)
    }

    /// Whether some active services stay off the page because of `servicesLimit`.
    static func leavesServicesOut(_ services: [Service]) -> Bool {
        offeredServices(services).count > servicesLimit
    }

    /// The most add-ons a page offers, equal to `addOns.max(30)` in firebase/functions/src/contracts/profile.ts: the
    /// first ones switched on, in her order, and Add-ons says so (SET-15).
    static let addOnsLimit = 30

    /// The add-ons a page offers: the ones switched on, in her order, the first `addOnsLimit`.
    static func limitedAddOns(_ addOns: [AddOn]) -> ArraySlice<AddOn> {
        addOns.filter(\.isOffered).sorted { ($0.position, $0.name) < ($1.position, $1.name) }.prefix(addOnsLimit)
    }

    /// Whether some add-ons that are switched on stay off the page because of `addOnsLimit`.
    static func leavesAddOnsOut(_ addOns: [AddOn]) -> Bool {
        addOns.filter(\.isOffered).count > addOnsLimit
    }

    /// The most credentials a page shows, equal to `credentials.max(20)` in
    /// firebase/functions/src/contracts/profile.ts: the first ones in her order, and Credentials says so (SET-15).
    static let credentialsLimit = 20

    /// Whether some credentials she shows stay off the page because of `credentialsLimit`.
    static func leavesCredentialsOut(_ credentials: [Credential]) -> Bool {
        credentials.filter(\.showOnBookingPage).count > credentialsLimit
    }
}
