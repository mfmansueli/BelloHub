//
//  WorkplaceMode+Icon.swift
//  BelloHub
//

/// The symbol of each mode on its choice card and in the readiness list: a storefront for her place, a car for the
/// trip to a client's home, two arrows for both.
extension WorkplaceMode {
    var icon: Icon {
        switch self {
        case .studio: .studio
        case .clientHomes: .homeVisit
        case .both: .bothPlaces
        }
    }
}
