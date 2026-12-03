//
//  FormsProReason.swift
//  BelloHub
//

import Foundation

/// What she was doing when the Pro sheet opened: the same sheet says why, and closing it returns there.
enum FormsProReason: String, CaseIterable, Identifiable, Sendable {
    case create
    case edit
    case send

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .create: "formsPro.title.create"
        case .edit: "formsPro.title.edit"
        case .send: "formsPro.title.send"
        }
    }
}
