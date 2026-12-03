//
//  FormSavedView.swift
//  BelloHub
//

import SwiftUI

/// A new form was saved: where it is now, and sending it now or later. "Send later" opens the form's page.
struct FormSavedView: View {
    let form: CustomForm
    let onNext: (FormBuilderNext) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                SuccessSeal()
                Text("forms.saved.title")
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(verbatim: summary).font(Typography.meta).foregroundStyle(Palette.ink2)
                Text("forms.saved.where").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.xl * 2)
            .padding(.bottom, Spacing.xl)
        }
        .accessibilityIdentifier("formSaved.scroll")
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Spacing.xs) {
                Button { onNext(.send(formID: form.formID)) } label: { Text("forms.page.send") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("formSaved.send")
                Button { onNext(.page(formID: form.formID)) } label: { Text("forms.saved.later") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("formSaved.later")
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .background(Palette.bg)
            .motionBar()
        }
        .navigationBarBackButtonHidden()
        .presentationDragIndicator(.visible)
    }

    private var summary: String {
        [form.title, FormsWording.questions(form.questions.count).resolved(in: locale)].joined(separator: " · ")
    }
}
