//
//  HomePrimaryAction.swift
//  BelloHub
//

/// Which round action is orange (D162): Open before the visit, Register during it, Book when nothing is left today.
/// Pure.
enum HomePrimaryAction {
    static func at(_ moment: HomeMoment) -> HomeAction {
        if moment.isInProgress { return .register }
        return moment.isToday ? .open : .book
    }
}
