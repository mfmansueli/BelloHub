//
//  RecordFieldPlace+Icon.swift
//  BelloHub
//

extension RecordFieldPlace {
    /// The person for what is always true about her, the calendar for what she writes on a day: the same two symbols
    /// on the field sheet, Saved options, the record and its History.
    var icon: Icon {
        switch self {
        case .client: .user
        case .visit: .calendar
        }
    }

    var tint: IconTile.Tint {
        switch self {
        case .client: .peach
        case .visit: .sage
        }
    }
}
