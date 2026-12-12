//
//  BeforeVisitUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// UI-test states of track C2 (master build plan): the appointment, Before you start, Home and Alerts. Called by
/// `UITestSeeding.seedIfRequested` after the boards' day (`-uiBoards`), so the track fills only this file and never
/// the shared one. `-uiBeforeYouStart` gives Renata's first visit the note she wrote on the booking page (CV-AN1) and
/// Marina's next visit a note of the professional's own, which Home's summary shows (CV-NT12). Fictional data. DEBUG
/// only.
enum BeforeVisitUITestSeeding {
    static let argument = "-uiBeforeYouStart"

    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {
        await seed(dependencies, arguments: ProcessInfo.processInfo.arguments)
    }

    @MainActor
    private static func seed(_ dependencies: AppDependencies, arguments: [String]) async {
        guard arguments.contains(argument), let repository = dependencies.vault.repository else { return }
        await write("Tenho pele sensível e é minha primeira vez", byClient: true,
                    on: RecordBoardsUITestSeeding.renataVisit, into: repository)
        await write("Perguntar como a pele reagiu ao peeling", byClient: false,
                    on: RecordBoardsUITestSeeding.marinaVisit, into: repository)
    }

    @MainActor
    private static func write(
        _ note: String, byClient: Bool, on id: UUID, into repository: any ClientRecordRepository
    ) async {
        guard var visit = try? await repository.appointment(id: id) else { return }
        visit.privateNote = note
        visit.noteByClient = byClient ? true : nil
        try? await repository.save(visit)
    }
}
#endif
