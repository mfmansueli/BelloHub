//
//  FormSendContext.swift
//  BelloHub
//

import Foundation

/// Where the send sheet was opened from (D220), which decides what it asks. One ViewModel serves both, so the record's
/// path and the forms' path never drift apart.
enum FormSendContext: Equatable {
    /// From a client's record (F8a): the client is known, so only "what" is asked; no "To" row, no "Change".
    case record
    /// From Forms and consents or a form's detail (F6-para): "Who is it for?" first; picking her makes the link and
    /// opens her chat at once.
    case forms

    /// A sheet opened on a link already made is the record's: it shows that link.
    static func make(clientID: UUID?, linkID: UUID?) -> FormSendContext {
        clientID == nil && linkID == nil ? .forms : .record
    }}
