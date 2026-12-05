//
//  AddOnShowsWith.swift
//  BelloHub
//

import Foundation

/// Which services an add-on shows with (D190), one owner for the app's choosers and the booking page. With nothing
/// chosen it shows with every service, as add-ons always did; otherwise with the services she chose and every service
/// in the categories she chose (names compared by `ServiceCategoryBlocks.key`). Pure.
enum AddOnShowsWith {
    /// Whether she limited the add-on to some services or categories.
    static func isLimited(_ addOn: AddOn) -> Bool {
        !(addOn.showsWithServiceIDs ?? []).isEmpty || !(addOn.showsWithCategories ?? []).isEmpty
    }

    static func applies(_ addOn: AddOn, to service: Service) -> Bool {
        guard isLimited(addOn) else { return true }
        if (addOn.showsWithServiceIDs ?? []).contains(service.id) { return true }
        let key = ServiceCategoryBlocks.key(service.category)
        return !key.isEmpty && (addOn.showsWithCategories ?? []).contains { ServiceCategoryBlocks.key($0) == key }
    }

    /// The add-ons that show with `service`, in the order given; every one when no service is chosen yet.
    static func offered(_ addOns: [AddOn], with service: Service?) -> [AddOn] {
        guard let service else { return addOns }
        return addOns.filter { applies($0, to: service) }
    }
}
