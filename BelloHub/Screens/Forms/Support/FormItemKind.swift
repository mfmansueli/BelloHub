//
//  FormItemKind.swift
//  BelloHub
//

import Foundation

/// What a form can hold, as the builder and the import's review draw it (D188; canvases formularios-refino item 3,
/// formularios-fotos item 1, formularios-fluxos F4 and F3c-mais): a question in the forms' pink, photos in the clients'
/// violet (the record's photos), files in the blue of the agenda, and a section heading and a signature, which the
/// "Add" menus offer too (D225). One owner for the icon and the color of each, in the tiles, the Add menus and the
/// rows.
enum FormItemKind: CaseIterable, Sendable {
    case question
    case section
    case photos
    case files
    case signature

    /// What an empty form's tiles offer: the three things she asks; a heading or a signature comes once there is
    /// something to head or sign.
    static let tiles: [FormItemKind] = [.question, .photos, .files]

    init(_ kind: FormQuestionKind) {
        switch kind {
        case .photoRequest: self = .photos
        case .fileRequest: self = .files
        case .section: self = .section
        case .signature: self = .signature
        case .text, .number, .singleChoice, .multipleChoice, .yesNo: self = .question
        }
    }

    var icon: Icon {
        switch self {
        case .question: .document
        case .section: .list
        case .photos: .camera
        case .files: .paperclip
        case .signature: .signature
        }
    }

    var area: IconTile.Area {
        switch self {
        case .question, .section, .signature: .forms
        case .photos: .clients
        case .files: .agenda
        }
    }

    /// The request kind a new item of this kind is; nil for the others, which open the question's editor.
    var requestKind: FormQuestionKind? {
        switch self {
        case .question, .section, .signature: nil
        case .photos: .photoRequest
        case .files: .fileRequest
        }
    }

    /// "Question", "Section", "Photos", "Files", "Signature".
    var title: LocalizedStringResource {
        switch self {
        case .question: LocalizedStringResource("formBuilder.tile.question")
        case .section: LocalizedStringResource("formBuilder.tile.section")
        case .photos: LocalizedStringResource("formBuilder.tile.photos")
        case .files: LocalizedStringResource("formBuilder.tile.files")
        case .signature: LocalizedStringResource("formBuilder.tile.signature")
        }
    }

    /// The line under a tile's name (only the tiles' three kinds have a tile).
    var detail: LocalizedStringResource? {
        switch self {
        case .question: LocalizedStringResource("formBuilder.tile.question.detail")
        case .photos: LocalizedStringResource("formBuilder.tile.photos.detail")
        case .files: LocalizedStringResource("formBuilder.tile.files.detail")
        case .section, .signature: nil
        }
    }

    /// The tile's and the menu item's accessibility identifier. The question's keeps the builder's older one, which
    /// the UI tests and the boards already use.
    var identifier: String {
        switch self {
        case .question: "formBuilder.addQuestion"
        case .section: "formBuilder.addSection"
        case .photos: "formBuilder.addPhotos"
        case .files: "formBuilder.addFiles"
        case .signature: "formBuilder.addSignature"
        }
    }
}
