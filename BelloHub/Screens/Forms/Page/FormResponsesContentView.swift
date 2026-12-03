//
//  FormResponsesContentView.swift
//  BelloHub
//

import SwiftUI

struct FormResponsesContentView: View {
    @State private var viewModel: FormAnswersViewModel
    @State private var host: FormsHost
    private let title: String

    init(viewModel: @autoclosure () -> FormAnswersViewModel, host: @autoclosure () -> FormsHost, title: String) {
        _viewModel = State(initialValue: viewModel())
        _host = State(initialValue: host())
        self.title = title
    }

    var body: some View {
        ScrollView {
            FormAnswersList(viewModel: viewModel, showsPoints: true) { host.route = $0 }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formResponses.scroll")
        .background(Palette.bg)
        .navigationTitle(Text("formAnswers.title"))
        .navigationSubtitle(Text(verbatim: title))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: viewModel.revision) { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .formsHost(host)
    }
}
