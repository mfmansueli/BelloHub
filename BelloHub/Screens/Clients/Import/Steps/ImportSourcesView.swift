//
//  ImportSourcesView.swift
//  BelloHub
//

import SwiftUI

/// 4.6 ImportClients, first step: where the clients come from. Phone contacts (the system picker) and a spreadsheet
/// (CSV). Other booking apps have no row until an import from them exists (D83). As the approved prototype has it
/// (D130): the bar's title, one intro line, the two rows, then the free-registration line (D42) and what is read. A
/// problem (L3 card) comes before the rows; the limit stays a status line (D125).
struct ImportSourcesView: View {
    let viewModel: ImportClientsViewModel
    let term: ClientTerm

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                header
                if let problem = viewModel.problem { problemNotice(problem) }
                sources
                notes
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.lg)
        }
        .background(Palette.bg)
    }

    // MARK: - Sections

    private var header: some View {
        ScreenIntro("import.sources.subtitle")
            .accessibilityIdentifier("importClients.sources.intro")
    }

    private var sources: some View {
        ListCard {
            ImportSourceRow(
                icon: .clients, area: .clients, title: "import.source.contacts.title",
                subtitle: "import.source.contacts.subtitle", identifier: "importClients.source.contacts",
                action: viewModel.chooseContacts
            )
            ImportSourceRow(
                icon: .document, area: .clients, title: "import.source.spreadsheet.title",
                subtitle: "import.source.spreadsheet.subtitle", identifier: "importClients.source.spreadsheet",
                action: viewModel.chooseSpreadsheet
            )
        }
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            RegistrationLimitNote(usage: viewModel.usage)
            FooterNote(text: "import.sources.privacy", icon: .lock)
        }
    }

    // MARK: - Problems

    /// A restricted contacts list explains itself and offers Settings; every other problem is one line.
    @ViewBuilder
    private func problemNotice(_ problem: ImportProblem) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            InlineNotice(style: .warning, title: Text(problem.title), message: Text(problem.message))
                .accessibilityIdentifier("importClients.problem")
            if problem == .contactsRestricted {
                Button { viewModel.openSettings() } label: { Text("import.openSettings") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("importClients.openSettingsButton")
            }
        }
    }
}
