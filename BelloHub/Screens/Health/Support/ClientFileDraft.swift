//
//  ClientFileDraft.swift
//  BelloHub
//

import Foundation

/// What she has entered in the File sheet (D188 H2.5) before anything is saved: the paper or file, what it is, its
/// name and its day. Nothing in it reaches a log or the network: it becomes a sealed `ClientFile` only when she saves.
struct ClientFileDraft: Equatable, Sendable {
    var document: ConsentDocument?
    /// The "What is it" chip she tapped (`ClientFileKind.id`); nil while none is.
    var kindID: String?
    /// Her name for it ("Blood test, November"); empty uses the chip's words, then the file's name.
    var label = ""
    /// The day of the paper (an exam's date), today at first.
    var date: Date
    /// The visit it belongs to, if she tied it to one.
    var recordID: UUID?

    init(date: Date) {
        self.date = date
    }

    init(editing file: ClientFile) {
        document = file.document
        label = file.label ?? ""
        date = file.createdAt
        recordID = file.recordID
    }
}
