//
//  FormsProReason.swift
//  BelloHub
//

import Foundation

/// What she was doing when the Pro sheet opened: it names the sheet (`FormsHost.proReason`), and closing it returns
/// there. The sheet's words are the same for every reason since D178 (the forms door).
enum FormsProReason: String, CaseIterable, Identifiable, Sendable {
    case create
    case edit
    case send

    var id: String { rawValue }
}
