//
//  ProfessionID+Icon.swift
//  BelloHub
//

/// The symbol of each profession on its choice card (D115), all outline, one weight.
extension ProfessionID {
    var icon: Icon {
        switch self {
        case .esthetician: .sparkle
        case .hair: .scissors
        case .lash: .lash
        case .nail: .nail
        case .makeup: .makeup
        case .tattoo: .tattoo
        case .barber: .barber
        case .massage: .massage
        case .waxing: .waxing
        case .braids: .braids
        case .injectables: .injectables
        case .footcare: .footcare
        case .other: .ellipsis
        }
    }
}
