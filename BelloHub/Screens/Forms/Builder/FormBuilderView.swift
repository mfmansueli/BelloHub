//
//  FormBuilderView.swift
//  BelloHub
//

import SwiftUI

/// The builder's entry: one of her forms, a draft she left half-done, or a new one from Blank, a template or a copy.
/// Lives in a sheet; its host gives the `NavigationStack`.
struct FormBuilderView: View {
    let draft: CustomForm
    /// A duplicate: the builder says it is a copy.
    var isCopy = false
    /// Opens scrolled to "Add up points".
    var startsAtPoints = false
    /// The client whose send waits for this form: the builder says she goes back to it.
    var returnsTo: String?
    /// After a new form is saved, where she goes; nil closes the builder.
    var onNext: ((FormBuilderNext) -> Void)?
    var onSaved: ((CustomForm) -> Void)?
    @Environment(FormsService.self) private var forms
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        FormBuilderContentView(
            viewModel: FormBuilderViewModel(
                draft: draft, isCopy: isCopy, returnsTo: returnsTo, offersSend: onNext != nil, forms: forms,
                responses: responses, links: links, toasts: toasts, onSaved: onSaved
            ),
            startsAtPoints: startsAtPoints, onNext: onNext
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
