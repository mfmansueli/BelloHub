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
}
