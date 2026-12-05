//
//  NewRecordFieldSheet.swift
//  BelloHub
//

import SwiftUI

/// "Novo campo" from any door outside More (a form answer 7C, the visit form 10I, the client's record 14G): the same
/// sheet (`FieldEditorSheet`), with a model of its own on her template as it is now. The door fixes the place and gets
/// the created field back through `onCreated`, to fill it or to show it.
struct NewRecordFieldSheet: View {
    let request: NewRecordFieldRequest
    let onCreated: (RecordFieldSetting) -> Void

    @State private var viewModel: RecordTemplateViewModel

    init(
        request: NewRecordFieldRequest, profile: ProfileService, services: (any AgendaRepository)? = nil,
        toasts: ToastService? = nil, onCreated: @escaping (RecordFieldSetting) -> Void
    ) {
        self.request = request
        self.onCreated = onCreated
        _viewModel = State(initialValue: .door(
            profile: profile, services: services, toasts: toasts, profession: request.profession
        ))
    }

    var body: some View {
        FieldEditorSheet(
            mode: .add, viewModel: viewModel, place: request.place, showsServices: request.showsServices,
            start: request.draft, note: request.note.map { Text(verbatim: $0) }, onSaved: onCreated
        )
        // Her fields as the vault has them now: another iPhone may have changed them since the app read them, and
        // adding one field saves the whole list.
        .task { await viewModel.loadAsync() }
    }
}
