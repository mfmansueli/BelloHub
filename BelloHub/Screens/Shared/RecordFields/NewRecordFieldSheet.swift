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
        let localization = InterfaceLocale.localization
        let catalog = (try? ProfessionCatalog.loadBundled(localization: localization))
            ?? ProfessionCatalog(localization: localization.rawValue, status: "needs_review", entries: [])
        let model = RecordTemplateViewModel(profile: profile, catalog: catalog, services: services, toasts: toasts)
        if let profession = request.profession { model.select(profession) }
        _viewModel = State(initialValue: model)
    }

    var body: some View {
        FieldEditorSheet(
            mode: .add, viewModel: viewModel, place: request.place, start: request.draft,
            note: request.note.map { Text(verbatim: $0) }, onSaved: onCreated
        )
        .task { await viewModel.loadServices() }
    }
}
