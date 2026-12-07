//
//  GoOnlineMinimums+Label.swift
//  BelloHub
//

import Foundation

extension GoOnlineMinimums.Item {
    /// What to add, as the line on a page already online says it ("Complete your page: add your address").
    var addLabel: LocalizedStringResource {
        switch self {
        case .name: LocalizedStringResource("goOnline.add.name", defaultValue: "add your name")
        case .link: LocalizedStringResource("goOnline.add.link", defaultValue: "choose your link")
        case .services:
            LocalizedStringResource("goOnline.add.services", defaultValue: "add a service with its time and price")
        case .hours: LocalizedStringResource("goOnline.add.hours", defaultValue: "add your hours")
        case .place: LocalizedStringResource("goOnline.add.place", defaultValue: "say where you see clients")
        }
    }
}
