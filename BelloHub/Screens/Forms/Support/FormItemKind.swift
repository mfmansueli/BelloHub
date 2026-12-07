//
//  FormItemKind.swift
//  BelloHub
//

import Foundation

/// The three things a form can ask for, as the builder draws them (D188; canvases formularios-refino item 3 and
/// formularios-fotos item 1): a question in the forms' pink, photos in the clients' violet (the record's photos), files
/// in the blue of the agenda. One owner for the icon and the color of each, in the tiles, the Add menu and the rows.
enum FormItemKind: CaseIterable, Sendable {
    case question
    case photos
    case files

    init(_ kind: FormQuestionKind) {
        switch kind {
        case .photoRequest: self = .photos
        case .fileRequest: self = .files
        case .text, .number, .singleChoice, .multipleChoice, .yesNo, .section, .signature: self = .question
        }
    }

    var icon: Icon {
        switch self {
        case .question: .document
        case .photos: .camera
        case .files: .paperclip
        }
    }

    var area: IconTile.Area {
        switch self {
        case .question: .forms
        case .photos: .clients
        case .files: .agenda
        }
    }

    /// The request kind a new item of this kind is; nil for a question, whose editor starts on one choice.
    var requestKind: FormQuestionKind? {
        switch self {
        case .question: nil
        case .photos: .photoRequest
        case .files: .fileRequest
        }
    }

    /// "Question", "Photos", "Files".
    var title: LocalizedStringResource {
        switch self {
        case .question: LocalizedStringResource("formBuilder.tile.question")
        case .photos: LocalizedStringResource("formBuilder.tile.photos")
        case .files: LocalizedStringResource("formBuilder.tile.files")
        }
    }

    /// The line under the tile's name.
    var detail: LocalizedStringResource {
        switch self {
        case .question: LocalizedStringResource("formBuilder.tile.question.detail")
        case .photos: LocalizedStringResource("formBuilder.tile.photos.detail")
        case .files: LocalizedStringResource("formBuilder.tile.files.detail")
        }
    }

    /// The tile's and the menu item's accessibility identifier. The question's keeps the builder's older one, which
    /// the UI tests and the boards already use.
    var identifier: String {
        switch self {
        case .question: "formBuilder.addQuestion"
        case .photos: "formBuilder.addPhotos"
        case .files: "formBuilder.addFiles"
        }
    }
}
