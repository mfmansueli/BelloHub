//
//  FormBuilderView.swift
//  BelloHub
//

import SwiftUI

/// The builder of one of her forms (FORMS-A), pushed from the library. It reads the Services and hands them to
/// FormBuilderContentView, which owns the ViewModel. FORMS-B opens it from the send sheet with onSaved, to go on
/// with the form she just made.
struct FormBuilderView: View {
    let draft: CustomForm
    /// The client whose send waits for this form: the builder says she goes back to it.
    var returnsTo: String?
    var onSaved: ((CustomForm) -> Void)?
    @Environment(FormsService.self) private var forms
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        FormBuilderContentView(
            viewModel: FormBuilderViewModel(
                draft: draft, forms: forms, responses: responses, toasts: toasts, onSaved: onSaved
            )
        )
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        FormBuilderView(draft: CustomForm(title: "Skin follow-up", createdAt: Date()))
    }
    .environment(FormsService(repository: InMemoryClientRecordRepository()))
}
#endif
