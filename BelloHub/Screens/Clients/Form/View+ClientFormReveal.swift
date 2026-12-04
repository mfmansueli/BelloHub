//
//  View+ClientFormReveal.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Makes this the place of `field` in the form: Save brings it on screen and opens its keyboard when it is the
    /// first with a problem.
    func revealed(as field: ClientFormField, by viewModel: ClientFormViewModel) -> some View {
        environment(\.fieldFocusRequest, viewModel.reveal?.field == field ? viewModel.reveal?.count ?? 0 : 0)
            .id(field)
    }

    /// On the form's scroll view: brings the first field with a problem on screen when Save found one.
    func revealsFirstIssue(of viewModel: ClientFormViewModel) -> some View {
        modifier(ClientFormRevealModifier(viewModel: viewModel))
    }
}

private struct ClientFormRevealModifier: ViewModifier {
    let viewModel: ClientFormViewModel
    @Environment(\.motionPolicy) private var policy

    func body(content: Content) -> some View {
        ScrollViewReader { proxy in
            content.onChange(of: viewModel.reveal?.count) { _, _ in
                guard let field = viewModel.reveal?.field else { return }
                withAnimation(MotionChange.animation(.settle, policy: policy)) {
                    proxy.scrollTo(field, anchor: .center)
                }
            }
        }
    }
}
